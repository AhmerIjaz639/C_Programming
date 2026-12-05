#define _DEFAULT_SOURCE            /* makes endian.h macros available */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <unistd.h>
#include <endian.h>
#include <pthread.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>

/* Swap the 4 bytes of a 32-bit number using shifts and masks only */
static uint32_t swap32(uint32_t v)
{
    return ((v & 0x000000FFu) << 24) |   /* byte 0 moves to byte 3 */
           ((v & 0x0000FF00u) << 8)  |   /* byte 1 moves to byte 2 */
           ((v & 0x00FF0000u) >> 8)  |   /* byte 2 moves to byte 1 */
           ((v & 0xFF000000u) >> 24);    /* byte 3 moves to byte 0 */
}

/* Host to network order. Network order is big-endian, so swap only on little-endian CPUs. */
static uint32_t my_htonl(uint32_t v)
{
#if __BYTE_ORDER == __LITTLE_ENDIAN
    return swap32(v);
#else
    return v;
#endif
}

/* Network to host order: the same operation in reverse */
static uint32_t my_ntohl(uint32_t v)
{
    return my_htonl(v);
}

struct client_info {
    int sockfd;
    struct sockaddr_in addr;
};

/* One thread runs this function for each connected client */
static void *handle_client(void *arg)
{
    struct client_info *ci = (struct client_info *)arg;
    uint32_t net_num;

    /* MSG_WAITALL: wait until all 4 bytes have arrived */
    while (recv(ci->sockfd, &net_num, sizeof(net_num), MSG_WAITALL) == (ssize_t)sizeof(net_num)) {
        uint32_t host_num = my_ntohl(net_num);
        printf("Thread: received %u from client\n", host_num);
        fflush(stdout);

        host_num += 1;                         /* the work done by the server */

        uint32_t reply = my_htonl(host_num);
        if (send(ci->sockfd, &reply, sizeof(reply), 0) != (ssize_t)sizeof(reply))
            break;
    }

    close(ci->sockfd);
    free(ci);                                  /* the thread owns this memory */
    return NULL;
}

int main(int argc, char *argv[])
{
    if (argc < 2) {
        fprintf(stderr, "usage: %s <port>\n", argv[0]);
        return 1;
    }

    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0) {
        perror("socket");
        return 1;
    }

    int yes = 1;
    setsockopt(sockfd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof(yes));

    struct sockaddr_in serv;
    memset(&serv, 0, sizeof(serv));
    serv.sin_family = AF_INET;
    serv.sin_addr.s_addr = INADDR_ANY;
    serv.sin_port = htons(atoi(argv[1]));

    if (bind(sockfd, (struct sockaddr *)&serv, sizeof(serv)) < 0) {
        perror("bind");
        return 1;
    }
    if (listen(sockfd, 5) < 0) {
        perror("listen");
        return 1;
    }
    printf("Threaded server listening on port %s\n", argv[1]);
    fflush(stdout);

    for (;;) {
        struct client_info *ci = malloc(sizeof(*ci));
        if (ci == NULL) {
            perror("malloc");
            return 1;
        }

        socklen_t len = sizeof(ci->addr);
        ci->sockfd = accept(sockfd, (struct sockaddr *)&ci->addr, &len);
        if (ci->sockfd < 0) {
            perror("accept");
            free(ci);
            continue;
        }

        pthread_t tid;
        if (pthread_create(&tid, NULL, handle_client, ci) != 0) {
            perror("pthread_create");
            close(ci->sockfd);
            free(ci);
            continue;
        }
        pthread_detach(tid);   /* resources are released automatically when the thread ends */
    }
}

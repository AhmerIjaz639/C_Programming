#define _DEFAULT_SOURCE

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <unistd.h>
#include <endian.h>
#include <netdb.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>

static uint32_t swap32(uint32_t v)
{
    return ((v & 0x000000FFu) << 24) |
           ((v & 0x0000FF00u) << 8)  |
           ((v & 0x00FF0000u) >> 8)  |
           ((v & 0xFF000000u) >> 24);
}

static uint32_t my_htonl(uint32_t v)
{
#if __BYTE_ORDER == __LITTLE_ENDIAN
    return swap32(v);
#else
    return v;
#endif
}

static uint32_t my_ntohl(uint32_t v)
{
    return my_htonl(v);
}

/* Usage: ./threaded_client <host> <port> <number> [number ...] */
int main(int argc, char *argv[])
{
    if (argc < 4) {
        fprintf(stderr, "usage: %s <host> <port> <number> [number ...]\n", argv[0]);
        return 1;
    }

    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0) {
        perror("socket");
        return 1;
    }

    struct hostent *server = gethostbyname(argv[1]);
    if (!server) {
        fprintf(stderr, "no such host\n");
        return 1;
    }

    struct sockaddr_in serv;
    memset(&serv, 0, sizeof(serv));
    serv.sin_family = AF_INET;
    memcpy(&serv.sin_addr.s_addr, server->h_addr, server->h_length);
    serv.sin_port = htons(atoi(argv[2]));

    if (connect(sockfd, (struct sockaddr *)&serv, sizeof(serv)) < 0) {
        perror("connect");
        return 1;
    }

    for (int i = 3; i < argc; i++) {
        uint32_t num = (uint32_t)strtoul(argv[i], NULL, 10);
        uint32_t net = my_htonl(num);

        if (send(sockfd, &net, sizeof(net), 0) != (ssize_t)sizeof(net)) {
            perror("send");
            break;
        }

        uint32_t reply;
        if (recv(sockfd, &reply, sizeof(reply), MSG_WAITALL) != (ssize_t)sizeof(reply)) {
            fprintf(stderr, "server closed the connection\n");
            break;
        }
        printf("Sent %u, server replied %u\n", num, my_ntohl(reply));
    }

    close(sockfd);
    return 0;
}

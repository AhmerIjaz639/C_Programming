#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <netdb.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>

void error(const char *msg)
{
    perror(msg);
    exit(1);
}

int main(int argc, char *argv[])
{
    if (argc < 3) {
        fprintf(stderr, "usage: %s <host> <port>\n", argv[0]);
        exit(1);
    }

    /* Socket setup and connect */
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0)
        error("socket");

    struct hostent *server = gethostbyname(argv[1]);
    if (!server) {
        fprintf(stderr, "no such host\n");
        exit(1);
    }

    struct sockaddr_in serv;
    memset(&serv, 0, sizeof(serv));
    serv.sin_family = AF_INET;
    memcpy(&serv.sin_addr.s_addr, server->h_addr, server->h_length);
    serv.sin_port = htons(atoi(argv[2]));

    if (connect(sockfd, (struct sockaddr *)&serv, sizeof(serv)) < 0)
        error("connect");

    /* Part 1: inspect the bytes of a short in host (little-endian) order */
    short s1 = 256;                              /* 0x0100 */
    unsigned char *b = (unsigned char *)&s1;     /* look at the memory byte by byte */

    printf("Value of s1 is %d and address is %p\n", s1, (void *)&s1);
    printf("Value at 1st byte is %u and address is %p\n", b[0], (void *)b);
    printf("Value at 2nd byte is %u and address is %p\n", b[1], (void *)(b + 1));

    /* Part 2: convert to network (big-endian) order and inspect again */
    s1 = htons(s1);
    printf("\n--- After htons() ---\n");
    printf("Value of s1 in big endian is %d\n", s1);
    printf("Value at 1st byte is %u\n", b[0]);
    printf("Value at 2nd byte is %u\n", b[1]);

    /* Send the 2 bytes to the server */
    if (write(sockfd, &s1, sizeof(short)) < 0)
        error("write");

    /* Read the reply */
    short s2;
    if (read(sockfd, &s2, sizeof(short)) != (ssize_t)sizeof(short))
        error("read");

    printf("\n--- Server Reply ---\n");
    printf("I got %d from server (raw network bytes)\n", s2);
    printf("After ntohs that is %d\n", ntohs(s2));

    close(sockfd);
    return 0;
}

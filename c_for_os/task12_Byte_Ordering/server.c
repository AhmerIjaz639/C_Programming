#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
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
    if (argc < 2) {
        fprintf(stderr, "usage: %s <port>\n", argv[0]);
        exit(1);
    }

    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0)
        error("socket");

    struct sockaddr_in serv, cli;
    memset(&serv, 0, sizeof(serv));
    serv.sin_family = AF_INET;
    serv.sin_addr.s_addr = INADDR_ANY;
    serv.sin_port = htons(atoi(argv[1]));

    if (bind(sockfd, (struct sockaddr *)&serv, sizeof(serv)) < 0)
        error("bind");
    if (listen(sockfd, 5) < 0)
        error("listen");
    printf("server listening on port %s\n", argv[1]);
    fflush(stdout);

    socklen_t clilen = sizeof(cli);
    for (;;) {
        int newsockfd = accept(sockfd, (struct sockaddr *)&cli, &clilen);
        if (newsockfd < 0)
            error("accept");

        short s1, s2;

        /* Read the raw 2 bytes exactly as they arrived */
        if (read(newsockfd, &s1, sizeof(short)) != (ssize_t)sizeof(short))
            error("read");
        printf("Server: I got raw bytes as integer: %d\n", s1);

        /* Convert from network order to host order */
        s2 = ntohs(s1);
        printf("Server: This in local byte ordering is: %d\n", s2);

        /* Use the number */
        ++s2;

        /* Convert back to network order before replying */
        s2 = htons(s2);
        if (write(newsockfd, &s2, sizeof(short)) < 0)
            error("write");

        close(newsockfd);
        fflush(stdout);
    }
}

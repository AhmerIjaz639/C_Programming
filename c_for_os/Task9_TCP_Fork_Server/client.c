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

    /* 1. Create the socket */
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0)
        error("socket");

    /* 2. Resolve the host name (for example localhost or 127.0.0.1) */
    struct hostent *server = gethostbyname(argv[1]);
    if (!server) {
        fprintf(stderr, "no such host\n");
        exit(1);
    }

    /* 3. Fill the server address */
    struct sockaddr_in serv;
    memset(&serv, 0, sizeof(serv));
    serv.sin_family = AF_INET;
    memcpy(&serv.sin_addr.s_addr, server->h_addr, server->h_length);
    serv.sin_port = htons(atoi(argv[2]));

    /* 4. Connect to the server */
    if (connect(sockfd, (struct sockaddr *)&serv, sizeof(serv)) < 0)
        error("connect");

    /* 5. Send a character, read the reply. Stop when Q is sent. */
    for (;;) {
        printf("Please enter a single char: ");
        char c;
        if (scanf(" %c", &c) != 1)         /* the space skips whitespace and newlines */
            break;

        if (write(sockfd, &c, 1) < 0)
            error("write");
        if (c == 'Q')
            break;

        if (read(sockfd, &c, 1) <= 0) {
            fprintf(stderr, "server closed the connection\n");
            break;
        }
        printf("I got %c from server\n", c);
    }

    close(sockfd);
    return 0;
}

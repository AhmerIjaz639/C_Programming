#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <netdb.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <netinet/in.h>

int main(int argc, char *argv[])
{
    if (argc < 3) {
        fprintf(stderr, "usage: %s <hostname> <port>\n", argv[0]);
        exit(1);
    }

    /* 1. Create the socket (IPv4, TCP) */
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0) {
        perror("socket");
        exit(1);
    }

    /* 2. Resolve the host name */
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

    /* 4. Connect (starts the TCP three-way handshake) */
    if (connect(sockfd, (struct sockaddr *)&serv, sizeof(serv)) < 0) {
        perror("connect");
        exit(1);
    }

    printf("Connected to %s:%s\n", argv[1], argv[2]);

    /* 5. Keep the connection open so it can be inspected with netstat or ss */
    printf("Holding connection open for 30 seconds... Inspect now with netstat!\n");
    fflush(stdout);
    sleep(30);

    /* 6. Close the connection */
    close(sockfd);
    printf("Connection closed.\n");
    return 0;
}

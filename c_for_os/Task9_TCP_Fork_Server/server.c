#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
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

    /* 1. Create the socket (IPv4, TCP) */
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0)
        error("socket");

    /* Let the kernel clean up finished children, so no zombies remain */
    signal(SIGCHLD, SIG_IGN);

    /* 2. Fill the server address */
    struct sockaddr_in serv, cli;
    memset(&serv, 0, sizeof(serv));
    serv.sin_family = AF_INET;
    serv.sin_addr.s_addr = INADDR_ANY;
    serv.sin_port = htons(atoi(argv[1]));

    /* 3. Bind the socket to the port */
    if (bind(sockfd, (struct sockaddr *)&serv, sizeof(serv)) < 0)
        error("bind");

    /* 4. Start listening (backlog of 5 waiting clients) */
    if (listen(sockfd, 5) < 0)
        error("listen");
    printf("Server listening on port %s\n", argv[1]);
    fflush(stdout);                        /* flush before fork() so children do not copy the buffer */

    socklen_t clilen = sizeof(cli);

    /* 5. Accept loop: one child process per client */
    for (;;) {
        int newsockfd = accept(sockfd, (struct sockaddr *)&cli, &clilen);
        if (newsockfd < 0)
            error("accept");

        pid_t pid = fork();
        if (pid < 0)
            error("fork");

        if (pid == 0) {
            /* Child: serve this client only */
            close(sockfd);                 /* child does not need the listening socket */
            char c;

            while (read(newsockfd, &c, 1) > 0) {
                printf("I got: %c from client\n", c);
                fflush(stdout);

                if (c == 'Q')
                    break;

                ++c;                       /* 'a' becomes 'b' */

                if (write(newsockfd, &c, 1) < 0)
                    error("write");
            }
            close(newsockfd);
            exit(0);
        }

        /* Parent: the child owns the connection now */
        close(newsockfd);
    }
}

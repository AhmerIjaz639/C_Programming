# Task 9: Concurrent TCP Server using fork()

Category: After Mids

## Objective

Build a TCP client and a concurrent server. The client sends one character, the server adds 1 to it and sends it back. The server creates a child process for every client so many clients can be served at the same time.

## Files

| File | Purpose |
| --- | --- |
| `server.c` | Concurrent server, one child process per client |
| `client.c` | Client that sends characters and prints the replies |
| `Makefile` | Build rules |

## Key Concepts

**Socket.** An endpoint for network communication. In C it is a file descriptor, so `read()` and `write()` work on it.

**TCP.** A reliable, connection-oriented protocol. Data arrives in order and is not lost.

**Concurrent server.** A server that handles several clients at the same time. Here it uses `fork()`.

## Connection Lifecycle

```
          SERVER                              CLIENT
       socket()                              socket()
       bind()
       listen()
       accept()  <------- handshake -------  connect()
       fork()
   parent: accept() again      child: read() / write()   <--->   write() / read()
                               child: close()                     close()
```

| Call | Purpose |
| --- | --- |
| `socket()` | Create the socket |
| `bind()` | Attach the socket to a port number |
| `listen()` | Mark the socket as waiting for connections |
| `accept()` | Wait for a client and return a new socket for it |
| `connect()` | Client side: connect to the server |

## Address Structure

```c
struct sockaddr_in serv;
memset(&serv, 0, sizeof(serv));
serv.sin_family = AF_INET;            // IPv4
serv.sin_addr.s_addr = INADDR_ANY;    // accept connections on any local address
serv.sin_port = htons(8080);          // port, converted to network byte order
```

## Server Code Explanation

1. The port number comes from the command line.
2. `signal(SIGCHLD, SIG_IGN)` tells the kernel to clean up finished children automatically, so no zombie processes are left.
3. `bind`, `listen` and `accept` set up the server as in the lifecycle above.
4. For every accepted client, `fork()` creates a child.
5. In the child:
   - `close(sockfd)` closes the listening socket, which the child does not need.
   - The child reads one character at a time. If it is `Q`, the loop ends. Otherwise it adds 1 and writes it back.
   - It then closes the client socket and exits.
6. In the parent, `close(newsockfd)` closes the parent's copy of the client socket and the loop goes back to `accept()`.

`fflush(stdout)` is called after the "listening" message. When output goes to a file, stdout is buffered, and without the flush each child would inherit and print a copy of that buffered line.

## Client Code Explanation

1. `gethostbyname` turns a name such as `localhost` into an address.
2. The address structure is filled in and `connect()` is called.
3. In a loop the client reads one character with `scanf(" %c", &c)`. The space before `%c` skips newlines.
4. It writes the character to the server. If it is `Q`, the loop ends.
5. Otherwise it reads the server reply and prints it.

## Build and Run

Terminal 1:

```bash
gcc -Wall -Wextra server.c -o server
./server 8080
```

Terminal 2:

```bash
gcc -Wall -Wextra client.c -o client
./client 127.0.0.1 8080
```

Sample session:

```text
Please enter a single char: a
I got b from server
Please enter a single char: h
I got i from server
Please enter a single char: Q
```

Server terminal:

```text
Server listening on port 8080
I got: a from client
I got: h from client
I got: Q from client
```

Start a second client in another terminal while the first is still connected. Both work at the same time because each has its own child process.

## Why the Child Closes the Listening Socket

After `fork()` the child has a copy of every open descriptor. The child only talks to one client, so it closes the listening socket. The parent likewise closes the client socket, because the child now handles it. Closing the unused descriptors keeps the reference counts correct and avoids descriptor leaks.

## Common Mistakes

- Forgetting `htons()` for the port number.
- Forgetting `close(newsockfd)` in the parent, which leaks a descriptor per client.
- Not handling zombie children (`SIGCHLD`).
- Starting the server on a port that is already in use (error: Address already in use).
- Starting the client before the server (error: Connection refused).

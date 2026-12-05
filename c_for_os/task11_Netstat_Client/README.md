# Task 11: TCP Client and Socket Inspection with netstat

Category: After Mids

## Objective

Write a minimal TCP client that connects to a server and keeps the connection open for 30 seconds, then use `netstat` (or `ss`) from another terminal to inspect the live connection.

## Files

| File | Purpose |
| --- | --- |
| `client4.c` | TCP client that connects and then sleeps for 30 seconds |
| `Makefile` | Build rules |

## Why Inspect Sockets

Network programs often fail with messages such as "Connection refused" or "Address already in use". To debug them, you need to see which process owns which connection and what state it is in. `netstat` and `ss` show this information.

## Key Concepts

**TCP states:**

| State | Meaning |
| --- | --- |
| `LISTEN` | A server is waiting for connections |
| `SYN_SENT` / `SYN_RECV` | The three-way handshake is in progress |
| `ESTABLISHED` | The connection is open and data can be exchanged |
| `TIME_WAIT` / `CLOSE_WAIT` | The connection is closing |

**netstat options used:**

| Option | Meaning |
| --- | --- |
| `-t` | Show TCP connections only |
| `-p` | Show the PID and program name that owns each connection |

On newer systems `ss -tpa` gives the same information.

**Ephemeral port.** The client does not choose its own port. The operating system assigns a temporary port number automatically.

## Code Explanation: client4.c

1. `socket(AF_INET, SOCK_STREAM, 0)` creates an IPv4 TCP socket.
2. `gethostbyname` resolves the host name.
3. The server address is filled into a `sockaddr_in`. The port goes through `htons`.
4. `connect()` starts the TCP three-way handshake.
5. After connecting, the program prints a message and calls `sleep(30)` so the connection stays open long enough to be inspected.
6. `close(sockfd)` ends the connection.

## Build and Run

Terminal 1: start any server on port 8080. For example, netcat:

```bash
nc -l -p 8080
```

or the server from Task 9:

```bash
./server 8080
```

Terminal 2: run the client.

```bash
gcc -Wall -Wextra client4.c -o client4
./client4 127.0.0.1 8080
```

Output:

```text
Connected to 127.0.0.1:8080
Holding connection open for 30 seconds... Inspect now with netstat!
```

Terminal 3: inspect while the client is sleeping.

```bash
netstat -tp | grep 8080
```

Sample result:

```text
tcp   0   0 localhost:38678   localhost:8080   ESTABLISHED   132/./client4
tcp   0   0 localhost:8080    localhost:38678  ESTABLISHED   129/nc
```

Alternative:

```bash
ss -tpa | grep 8080
```

## How to Read the Output

| Field | Meaning |
| --- | --- |
| `localhost:38678` | The client's own address and its temporary port |
| `localhost:8080` | The server's address and port |
| `ESTABLISHED` | The connection is open |
| `132/./client4` | PID and name of the process that owns the connection |

Two lines appear because both ends of the connection are on the same machine, so each end shows up as its own entry.

## Common Mistakes

- Running `netstat` after the 30 seconds are over. The connection is gone by then.
- Closing the socket immediately. Without the `sleep`, the connection will not stay in the ESTABLISHED state long enough to see.
- Starting the client without a server. It fails with Connection refused.
- Using `netstat` without `-p`, which hides the process information (some systems need `sudo` to see other users' processes).

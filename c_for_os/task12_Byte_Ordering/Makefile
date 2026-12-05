CC = gcc
CFLAGS = -Wall -Wextra

all: client3 server

client3: client3.c
	$(CC) $(CFLAGS) -o client3 client3.c

server: server.c
	$(CC) $(CFLAGS) -o server server.c

clean:
	rm -f client3 server

.PHONY: all clean

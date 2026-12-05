CC = gcc
CFLAGS = -Wall -Wextra -pthread

all: threaded_server threaded_client dining

threaded_server: threaded_server.c
	$(CC) $(CFLAGS) -o threaded_server threaded_server.c

threaded_client: threaded_client.c
	$(CC) $(CFLAGS) -o threaded_client threaded_client.c

dining: dining.c
	$(CC) $(CFLAGS) -o dining dining.c

clean:
	rm -f threaded_server threaded_client dining

.PHONY: all clean

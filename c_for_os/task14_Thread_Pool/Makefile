CC = gcc
CFLAGS = -Wall -Wextra -pthread

matadd: matadd.c
	$(CC) $(CFLAGS) -o matadd matadd.c

run: matadd
	./matadd

clean:
	rm -f matadd

.PHONY: run clean

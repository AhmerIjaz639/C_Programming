CC = gcc
CFLAGS = -Wall -Wextra

signal_demo: signal_demo.c
	$(CC) $(CFLAGS) -o signal_demo signal_demo.c -lm

run: signal_demo
	./signal_demo

clean:
	rm -f signal_demo

.PHONY: run clean

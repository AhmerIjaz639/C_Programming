CC = gcc
CFLAGS = -Wall -Wextra

all: prod restock

prod: prod.c myheader.h
	$(CC) $(CFLAGS) -o prod prod.c

restock: restock.c myheader.h
	$(CC) $(CFLAGS) -o restock restock.c

clean:
	rm -f prod restock

.PHONY: all clean

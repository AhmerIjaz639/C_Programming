CC = gcc
CFLAGS = -Wall -I/usr/include/tirpc
LDLIBS = -ltirpc

all: square_server square_client

# rpcgen creates four files from the interface definition
square.h square_svc.c square_clnt.c square_xdr.c: square.x
	rpcgen -C square.x

square_server: server.c square_svc.c square_xdr.c square.h
	$(CC) $(CFLAGS) -o square_server server.c square_svc.c square_xdr.c $(LDLIBS)

square_client: client.c square_clnt.c square_xdr.c square.h
	$(CC) $(CFLAGS) -o square_client client.c square_clnt.c square_xdr.c $(LDLIBS)

clean:
	rm -f square_server square_client square.h square_svc.c square_clnt.c square_xdr.c

.PHONY: all clean

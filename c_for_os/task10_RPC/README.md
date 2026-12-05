# Task 10: Remote Procedure Call (RPC) with rpcgen

Category: After Mids

## Objective

Call a function that runs on another machine as if it were a normal local function. The program squares a number on the server and returns the result to the client.

## Files

| File | Purpose |
| --- | --- | --- |
| `square.x`   | Interface definition (the contract) |
| `server.c`   | The real function that does the work |
| `client.c`   | Calls the remote function |
| `Makefile`   | Runs `rpcgen` and builds both programs |
| `square.h`, `square_clnt.c`, `square_svc.c`, `square_xdr.c` | `rpcgen` | Generated automatically |

Only the first four files are written by hand. The other four are created by `rpcgen`.

## Key Concepts

**Sockets versus RPC.** With sockets the programmer must create sockets, connect, convert numbers to bytes, write, read and parse. With RPC the programmer writes a normal function call. The generated code does all the network work.

**Stub.** Generated code that hides the network steps.

- Client stub (`square_clnt.c`): packs the argument, sends it, waits for the reply and unpacks it.
- Server skeleton (`square_svc.c`): receives requests, unpacks the argument and calls your function.

**XDR (External Data Representation).** A standard way to encode data so that machines with different architectures understand each other. `square_xdr.c` contains the encode and decode functions.

**rpcbind.** A background service that keeps a list of which program is listening on which port. The client asks it where to find the server.

## How the Files Fit Together

```
square.x
    |
  rpcgen -C square.x
    |
    +--> square.h        shared header
    +--> square_clnt.c   client stub
    +--> square_svc.c    server skeleton
    +--> square_xdr.c    data encoding

client.c  + square_clnt.c + square_xdr.c  --> square_client
server.c  + square_svc.c  + square_xdr.c  --> square_server
```

## The Interface: square.x

This is not C. It is the RPC interface definition language.

```c
struct square_in  { long arg1; };
struct square_out { long res1; };

program SQUARE_PROG {
    version SQUARE_VERS {
        square_out SQUAREPROC(square_in) = 1;
    } = 1;
} = 0x31230000;
```

| Part | Meaning |
| --- | --- |
| `square_in` / `square_out` | Input and output data types |
| `SQUAREPROC(...) = 1` | The procedure and its procedure number |
| `= 1` after the version block | Version number |
| `0x31230000` | Unique program number chosen by the programmer |

## Server Code: server.c

```c
square_out *squareproc_1_svc(square_in *inp, struct svc_req *rqstp)
{
    static square_out out;
    out.res1 = inp->arg1 * inp->arg1;
    return &out;
}
```

- The function name follows the rule `<procedure name in lowercase>_<version>_svc`.
- `out` is `static` because the function returns its address. A normal local variable would be destroyed when the function returns, and the stub would read invalid memory. A `static` variable lives for the whole program.
- The function returns a pointer to the result, which is how RPC returns values.

## Client Code: client.c

1. `clnt_create(host, SQUARE_PROG, SQUARE_VERS, "tcp")` creates a handle to the remote server.
2. The input structure is filled in.
3. `squareproc_1(&in, cl)` is the remote call. The name follows `<procedure name in lowercase>_<version>`.
4. A `NULL` result means the call failed, and `clnt_perror` shows why.
5. The result is printed, then `clnt_destroy` frees the handle.

## Building on Modern Linux

Sun RPC is now provided by the `libtirpc` library, so two extra options are needed:

- `-I/usr/include/tirpc` to find the headers
- `-ltirpc` to link the library

If the headers are missing, install the packages first:

```bash
sudo apt install libtirpc-dev rpcbind
```

The `Makefile` already includes these options. The `rpcgen` generated file `square_xdr.c` may print an "unused variable buf" warning. It is harmless.

## Build and Run

```bash
sudo service rpcbind start     # once, if rpcbind is not running
make

# Terminal 1
./square_server &

# Terminal 2
./square_client 127.0.0.1 9
```

Output:

```text
result is 81
```

## Common Mistakes

- Forgetting `static` on the result variable in the server.
- Returning the value instead of a pointer to it.
- Using the wrong function name (`squareproc_1_svc` on the server, `squareproc_1` on the client).
- Forgetting `-I/usr/include/tirpc` and `-ltirpc`.
- Not starting `rpcbind`, which gives an RPC: Port mapper failure error.
- Editing the generated files. They are overwritten the next time `rpcgen` runs.

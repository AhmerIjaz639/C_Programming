# Task 12: Byte Ordering (Endianness, htons and ntohs)

Category: After Mids

## Objective

Show how a 16-bit number is stored in memory, how `htons()` and `ntohs()` change the byte order, and why network programs must convert numbers before sending them.

## Files

| File | Purpose |
| --- | --- |
| `client3.c` | Inspects bytes before and after `htons`, sends a number, prints the reply |
| `server.c` | Reads a number, converts it, adds 1 and replies |
| `Makefile` | Build rules |

## The Problem

The number 256 is `0x0100`. It has two bytes:

- High byte (most significant): `0x01`
- Low byte (least significant): `0x00`

Different computers store these bytes in different orders:

| Order | Stored as | Used by |
| --- | --- | --- |
| Little-endian | `00 01` (low byte first) | Intel and AMD (x86) CPUs |
| Big-endian | `01 00` (high byte first) | The Internet (network byte order) |

If a little-endian machine sent 256 without conversion, the receiver could read it as 1. So the rule is: numbers on the network are always sent in big-endian order.

```
Number 0x0100 (256)

Address:             0      1
Little-endian host:  00     01
Big-endian network:  01     00
```

## Conversion Functions

| Function | Meaning | Size |
| --- | --- | --- |
| `htons()` | Host to network, short | 16 bits (port numbers) |
| `ntohs()` | Network to host, short | 16 bits |
| `htonl()` | Host to network, long | 32 bits (IPv4 addresses) |
| `ntohl()` | Network to host, long | 32 bits |

On a big-endian machine these functions do nothing. On a little-endian machine they swap the bytes.

## Looking at Memory Byte by Byte

```c
short s1 = 256;
unsigned char *b = (unsigned char *)&s1;   // treat the same memory as single bytes

b[0]   // first byte in memory
b[1]   // second byte in memory
```

A `char` pointer moves one byte at a time, so it lets the program see exactly how the number is stored.

## Code Explanation

**client3.c**

1. Creates the socket and connects to the server.
2. Prints `s1`, `b[0]` and `b[1]` before the conversion.
3. Calls `s1 = htons(s1)` and prints them again.
4. Writes the 2 bytes to the server.
5. Reads the reply and prints it raw and after `ntohs`.

**server.c**

1. Reads 2 raw bytes into `s1` and prints them as received.
2. Converts with `ntohs` to get the real value.
3. Adds 1.
4. Converts back with `htons` and writes the reply.

## Build and Run

```bash
make

# Terminal 1
./server 8080

# Terminal 2
./client3 127.0.0.1 8080
```

## Output (on a little-endian x86 machine)

Client:

```text
Value of s1 is 256 and address is 0x7ffe0c02d1d8
Value at 1st byte is 0 and address is 0x7ffe0c02d1d8
Value at 2nd byte is 1 and address is 0x7ffe0c02d1d9

--- After htons() ---
Value of s1 in big endian is 1
Value at 1st byte is 1
Value at 2nd byte is 0

--- Server Reply ---
I got 257 from server (raw network bytes)
After ntohs that is 257
```

Server:

```text
server listening on port 8080
Server: I got raw bytes as integer: 1
Server: This in local byte ordering is: 256
```

The addresses will be different on every run.

## Tracing the Numbers

| Step | Value | Bytes in memory (b[0], b[1]) |
| --- | --- | --- |
| `s1 = 256` | 256 | 0, 1 |
| After `htons(s1)` | 1 | 1, 0 |
| Server reads raw | 1 | 1, 0 |
| After `ntohs` | 256 | 0, 1 |
| After `++` | 257 | 1, 1 |
| After `htons` | 257 | 1, 1 |

After `htons` the variable holds the value 1 when printed on the little-endian machine. This does not mean the number changed. The bytes are now in network order, which looks like a different number if read as a host integer.

The final reply shows 257 both before and after `ntohs` because 257 is `0x0101`, and both bytes are equal, so swapping them changes nothing.

## Common Mistakes

- Forgetting `htons()` for port numbers.
- Sending a multi-byte number without converting it.
- Using `htons` for 32-bit values. Use `htonl`.
- Converting twice in the same direction.
- Using `char` instead of `unsigned char` when printing bytes, which can show negative numbers.

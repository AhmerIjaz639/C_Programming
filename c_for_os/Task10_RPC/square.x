/* Input: what the client sends to the server */
struct square_in {
    long arg1;
};

/* Output: what the server returns to the client */
struct square_out {
    long res1;
};

program SQUARE_PROG {
    version SQUARE_VERS {
        square_out SQUAREPROC(square_in) = 1;   /* procedure number 1 */
    } = 1;                                      /* version number 1 */
} = 0x31230000;                                 /* unique program number */

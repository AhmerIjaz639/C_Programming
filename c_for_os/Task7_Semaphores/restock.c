#include "myheader.h"

/* Adds donuts back to the shop. Usage: ./restock <plain> <choc> <sugar> */
int main(int argc, char *argv[])
{
    struct sembuf sops[NITEMS];
    int sem_id;

    if (argc != 4) {
        fprintf(stderr, "Usage: %s <plain> <chocolate> <sugar>\n", argv[0]);
        return 1;
    }

    sem_id = semget(SEMKEY, NITEMS, 0666);
    if (sem_id < 0) {
        perror("semget (run ./prod first to create the set)");
        return 1;
    }

    int nops = 0;
    for (int i = 0; i < NITEMS; i++) {
        int qty = atoi(argv[i + 1]);
        if (qty <= 0)
            continue;                      /* skip 0: sem_op 0 means wait for zero */
        sops[nops].sem_num = i;
        sops[nops].sem_op  = (short)qty;   /* positive means add */
        sops[nops].sem_flg = 0;
        nops++;
    }

    if (nops == 0) {
        fprintf(stderr, "Nothing to add\n");
        return 1;
    }

    if (semop(sem_id, sops, nops) < 0) {
        perror("semop");
        return 1;
    }

    printf("Restocked Plain: %s, Chocolate: %s, Sugar: %s\n", argv[1], argv[2], argv[3]);
    return 0;
}

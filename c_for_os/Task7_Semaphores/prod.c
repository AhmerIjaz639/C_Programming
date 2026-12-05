#include "myheader.h"

int main(void)
{
    int sem_id;
    struct sembuf sops[NITEMS];
    union semun arg;
    unsigned short val[NITEMS];

    /* Step 1: create the set, or connect to it if it already exists */
    sem_id = semget(SEMKEY, NITEMS, IPC_CREAT | IPC_EXCL | 0666);
    if (sem_id < 0) {
        sem_id = semget(SEMKEY, NITEMS, 0666);
        if (sem_id < 0) {
            perror("semget");
            exit(1);
        }
    } else {
        /* the set is new, so set the starting stock */
        val[PLAIN] = 2;
        val[CHOC]  = 3;
        val[SUGAR] = 4;
        arg.array = val;
        if (semctl(sem_id, 0, SETALL, arg) < 0) {
            perror("semctl SETALL");
            exit(1);
        }
    }

    /* Step 2: read and show the current stock */
    arg.array = val;
    if (semctl(sem_id, 0, GETALL, arg) < 0) {
        perror("semctl GETALL");
        exit(1);
    }
    printf("Current values are Plain: %d, Chocolate: %d, Sugar: %d\n",
           val[PLAIN], val[CHOC], val[SUGAR]);

    /* Step 3: ask what the customer wants */
    printf("Enter how many Plain, Chocolate and Sugar donuts you want: ");
    if (scanf("%hu %hu %hu", &val[PLAIN], &val[CHOC], &val[SUGAR]) != 3) {
        fprintf(stderr, "Invalid input\n");
        exit(1);
    }

    /* Step 4: fill one operation card per requested item (negative means take).
       Items with quantity 0 are skipped, because sem_op == 0 would mean
       "wait until this semaphore becomes zero", which is not what we want. */
    int nops = 0;
    for (int i = 0; i < NITEMS; i++) {
        if (val[i] == 0)
            continue;
        sops[nops].sem_num = i;
        sops[nops].sem_op  = -(short)val[i];
        sops[nops].sem_flg = 0;
        nops++;
    }

    if (nops == 0) {
        printf("Nothing requested.\n");
        return 0;
    }

    /* Step 5: one atomic call. All requested items are taken together,
       or the process sleeps until all of them are available. */
    if (semop(sem_id, sops, nops) < 0) {
        perror("semop failed");
        exit(1);
    }

    /* Step 6: show the new stock */
    arg.array = val;
    if (semctl(sem_id, 0, GETALL, arg) < 0) {
        perror("semctl GETALL");
        exit(1);
    }
    printf("New values are Plain: %d, Chocolate: %d, Sugar: %d\n",
           val[PLAIN], val[CHOC], val[SUGAR]);

    return 0;
}

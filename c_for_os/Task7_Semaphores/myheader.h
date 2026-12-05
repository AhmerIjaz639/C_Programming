#ifndef MYHEADER_H
#define MYHEADER_H

#include <stdio.h>
#include <stdlib.h>
#include <sys/types.h>
#include <sys/ipc.h>
#include <sys/sem.h>

#define SEMKEY 456   /* key shared by all programs that use this semaphore set */
#define NITEMS 3     /* number of semaphores in the set */

/* index of each item inside the semaphore set */
#define PLAIN 0
#define CHOC  1
#define SUGAR 2

/* Linux does not define union semun, so the program must define it */
union semun {
    int val;                 /* used with SETVAL */
    struct semid_ds *buf;    /* used with IPC_STAT / IPC_SET */
    unsigned short *array;   /* used with GETALL / SETALL */
};

#endif

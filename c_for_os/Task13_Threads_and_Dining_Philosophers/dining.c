#define _GNU_SOURCE        /* needed for semtimedop() */

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <errno.h>
#include <time.h>
#include <stdatomic.h>
#include <pthread.h>
#include <sys/ipc.h>
#include <sys/sem.h>

#define N 5               /* number of philosophers and chopsticks */
#define SEMKEY 789

#ifndef RUN_SECONDS
#define RUN_SECONDS 15    /* how long the simulation runs */
#endif

union semun {
    int val;
    struct semid_ds *buf;
    unsigned short *array;
};

static int sem_id;
static atomic_int stop = 0;    /* set by main when the time is up */

/* P operation: take a chopstick (counter minus 1).
   It waits in short timed steps so that the thread can notice the stop flag.
   Returns 0 on success, -1 if the program is stopping. */
static int lock_chopstick(int num)
{
    struct sembuf op = { (unsigned short)num, -1, 0 };
    struct timespec ts = { 0, 100 * 1000 * 1000 };   /* 100 ms */

    while (!atomic_load(&stop)) {
        if (semtimedop(sem_id, &op, 1, &ts) == 0)
            return 0;
        if (errno != EAGAIN && errno != EINTR) {
            perror("semtimedop");
            return -1;
        }
    }
    return -1;
}

/* V operation: put a chopstick back (counter plus 1) */
static void unlock_chopstick(int num)
{
    struct sembuf op = { (unsigned short)num, 1, 0 };
    semop(sem_id, &op, 1);
}

static void *philosopher(void *arg)
{
    int id = *(int *)arg;
    int left = id;
    int right = (id + 1) % N;

    while (!atomic_load(&stop)) {
        /* 1. Thinking */
        usleep((rand() % 500 + 100) * 1000);
        printf("Philosopher #%d wants to eat\n", id);

        /* 2. Deadlock prevention: the last philosopher picks up in the opposite order */
        int first  = (id == N - 1) ? right : left;
        int second = (id == N - 1) ? left  : right;

        if (lock_chopstick(first) < 0)
            break;
        if (lock_chopstick(second) < 0) {
            unlock_chopstick(first);     /* stopping: give back what we hold */
            break;
        }

        /* 3. Eating */
        printf("Philosopher #%d GOING TO EAT\n", id);
        usleep((rand() % 500 + 100) * 1000);
        printf("Philosopher #%d done eating, releasing chopsticks\n", id);

        /* 4. Put both chopsticks back */
        unlock_chopstick(left);
        unlock_chopstick(right);
    }
    return NULL;
}

int main(void)
{
    pthread_t tid[N];
    int ids[N];
    union semun arg;
    unsigned short vals[N];

    /* One semaphore per chopstick */
    sem_id = semget(SEMKEY, N, IPC_CREAT | 0666);
    if (sem_id < 0) {
        perror("semget");
        return 1;
    }

    /* All chopsticks start free (value 1) */
    for (int i = 0; i < N; i++)
        vals[i] = 1;
    arg.array = vals;
    if (semctl(sem_id, 0, SETALL, arg) < 0) {
        perror("semctl SETALL");
        return 1;
    }

    /* Start the philosopher threads */
    for (int i = 0; i < N; i++) {
        ids[i] = i;
        pthread_create(&tid[i], NULL, philosopher, &ids[i]);
    }

    sleep(RUN_SECONDS);
    printf("Main: Time up! Cleaning up...\n");

    /* Ask the threads to stop, then wait for them */
    atomic_store(&stop, 1);
    for (int i = 0; i < N; i++)
        pthread_join(tid[i], NULL);

    /* Remove the semaphore set from the kernel */
    semctl(sem_id, 0, IPC_RMID);
    printf("Main: Semaphores cleaned up. Exiting.\n");
    return 0;
}

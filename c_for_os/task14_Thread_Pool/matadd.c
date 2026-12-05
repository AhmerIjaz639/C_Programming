#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>

#define ROWS 8
#define COLS 8
#define THREADS 4
#define CHUNK 2          /* each task adds 2 rows */
#define MAXTASK 64

int A[ROWS][COLS], B[ROWS][COLS], C[ROWS][COLS];

/* One task: add rows r0 up to (but not including) r1 */
typedef struct {
    int r0, r1;
} task_t;

/* Shared task queue and synchronization variables */
static task_t queue[MAXTASK];
static int head = 0, tail = 0;     /* queue positions */
static int done = 0, total = 0;    /* finished tasks and total tasks */
static int stopping = 0;           /* shutdown flag */

static pthread_mutex_t mtx = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t work = PTHREAD_COND_INITIALIZER;   /* wakes workers */
static pthread_cond_t fin  = PTHREAD_COND_INITIALIZER;   /* wakes main when all work is done */

static void *worker(void *arg)
{
    long id = (long)arg;

    for (;;) {
        /* Step 1: take a task from the queue (inside the lock) */
        pthread_mutex_lock(&mtx);

        /* Sleep while the queue is empty and we are not shutting down */
        while (head == tail && !stopping)
            pthread_cond_wait(&work, &mtx);

        /* Queue empty and shutdown requested: exit the thread */
        if (head == tail && stopping) {
            pthread_mutex_unlock(&mtx);
            break;
        }

        task_t t = queue[head++ % MAXTASK];
        pthread_mutex_unlock(&mtx);

        /* Step 2: do the addition. No lock needed, each task uses its own rows. */
        for (int i = t.r0; i < t.r1; i++)
            for (int j = 0; j < COLS; j++)
                C[i][j] = A[i][j] + B[i][j];

        printf("Thread %ld added rows %d to %d\n", id, t.r0, t.r1 - 1);

        /* Step 3: report completion */
        pthread_mutex_lock(&mtx);
        if (++done == total)
            pthread_cond_signal(&fin);     /* last task finished: wake main */
        pthread_mutex_unlock(&mtx);
    }
    return NULL;
}

int main(void)
{
    /* 1. Fill the matrices */
    for (int i = 0; i < ROWS; i++) {
        for (int j = 0; j < COLS; j++) {
            A[i][j] = i + j;
            B[i][j] = 1;
        }
    }

    /* 2. Put the tasks in the queue */
    for (int r = 0; r < ROWS; r += CHUNK) {
        queue[tail++ % MAXTASK] = (task_t){ r, r + CHUNK };
        total++;
    }

    /* 3. Start the worker pool */
    pthread_t th[THREADS];
    for (long i = 0; i < THREADS; i++)
        pthread_create(&th[i], NULL, worker, (void *)i);

    /* 4. Wait until every task is done */
    pthread_mutex_lock(&mtx);
    while (done < total)
        pthread_cond_wait(&fin, &mtx);
    pthread_mutex_unlock(&mtx);

    /* 5. Shut the pool down: wake all sleeping workers so they can exit */
    pthread_mutex_lock(&mtx);
    stopping = 1;
    pthread_cond_broadcast(&work);
    pthread_mutex_unlock(&mtx);

    for (int i = 0; i < THREADS; i++)
        pthread_join(th[i], NULL);

    /* 6. Print the result */
    printf("\nC = A + B:\n");
    for (int i = 0; i < ROWS; i++) {
        for (int j = 0; j < COLS; j++)
            printf("%3d", C[i][j]);
        printf("\n");
    }
    return 0;
}

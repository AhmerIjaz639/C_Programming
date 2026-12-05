#define _POSIX_C_SOURCE 200809L   /* unlock modern POSIX signal features */

#include <math.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>

#ifndef LOOP_COUNT
#define LOOP_COUNT 1000000000     /* about 3 to 5 seconds of CPU work per phase */
#endif

/* Custom signal handler: runs instead of the default action */
static void my_sig_handler(int signo)
{
    printf("Handler called for %d\n", signo);
}

int main(void)
{
    struct sigaction act;
    sigset_t sig_mask;
    double sum = 0.0;
    double x;

    /* Configure the handler */
    act.sa_handler = my_sig_handler;
    act.sa_flags = 0;
    sigemptyset(&act.sa_mask);

    /* Phase 1: default behavior. Ctrl+C kills the program here. */
    printf("Before handler is installed\n");
    for (int i = 0; i < LOOP_COUNT; ++i) {
        x = (rand() + 0.5) / (RAND_MAX + 1.0);
        sum += sin(x);
    }

    /* Phase 2: install the handler for SIGINT and SIGSEGV */
    if (sigaction(SIGINT, &act, NULL) == -1) {
        perror("Failed to set SIGINT handler");
        return 1;
    }
    if (sigaction(SIGSEGV, &act, NULL) == -1) {
        perror("Failed to set SIGSEGV handler");
        return 1;
    }

    /* Phase 3: handler installed. Ctrl+C now prints a message instead of killing. */
    printf("After handler is installed\n");
    for (int i = 0; i < LOOP_COUNT; ++i) {
        x = (rand() + 0.5) / (RAND_MAX + 1.0);
        sum += sin(x);
    }

    /* Phase 4: block SIGALRM. A SIGALRM sent now stays pending. */
    sigemptyset(&sig_mask);
    sigaddset(&sig_mask, SIGALRM);
    if (sigprocmask(SIG_BLOCK, &sig_mask, NULL) == -1) {
        perror("Failed to install mask");
        return 1;
    }

    printf("SIGALRM is now blocked\n");
    for (int i = 0; i < LOOP_COUNT; ++i) {
        x = (rand() + 0.5) / (RAND_MAX + 1.0);
        sum += sin(x);
    }

    /* Phase 5: unblock SIGALRM. A pending SIGALRM is delivered now. */
    printf("Going to unblock SIGALRM\n");
    if (sigprocmask(SIG_UNBLOCK, &sig_mask, NULL) == -1) {
        perror("Failed to unblock signal mask");
        return 1;
    }

    printf("SIGALRM is now unblocked\n");
    (void)sum;   /* avoid unused-value warning */
    return 0;
}

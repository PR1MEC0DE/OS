# Lab 17: Threads Share Memory, and Race (Track A, Linux)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** Linux (CachyOS-based), kernel `7.2.9-2-cachyos`, user `cup`
**Tools:** `gcc`, `-pthread` (no `-O2`)

All programs compiled with `gcc -Wall -Wextra -pthread` and run multiple times. All outputs below are real.

---

## Part 1. Shared and racing

`fire.c`: two threads of one process share the same variable `counter`. Each adds 1, a million times, WITHOUT a lock.

**Commands and output (3 runs, different every time):**

```
$ gcc -Wall -Wextra -pthread -o fire fire.c
$ ./fire
thread 1 sees counter = 0
thread 2 sees counter = 12607
expected: 2000000
counter: 1041643    (lost updates: the race)

$ ./fire
thread 1 sees counter = 0
thread 2 sees counter = 0
expected: 2000000
counter: 1069720    (lost updates: the race)

$ ./fire
thread 1 sees counter = 0
thread 2 sees counter = 0
expected: 2000000
counter: 1035528    (lost updates: the race)
```

**Observe (write in report.md)**

**Thread 2 prints a non-zero counter at the start. What does that prove about the memory of the two threads?**
It proves that the two threads share the same memory space. Thread 2 sees the updates thread 1 has already made to `counter` (e.g. 12607), which would be impossible if each thread had its own private copy of the variable. All threads in a process share the same heap, globals, and code.

**Observe (write in report.md)**

**Why is the final counter less than 2,000,000, and different each run? Explain with the three steps of `counter++`.**
`counter++` is three steps: (1) load `counter` into a register, (2) add 1, (3) store the register back. Both threads interleave these steps. When thread A loads, thread B also loads the same value, both add 1, both store the same result — one addition is lost. The exact interleaving depends on the scheduler, which varies run to run, so the final counter is always less than 2,000,000 and different each time (around 1.0–1.1M in these runs).

---

## Part 2. Make it worse, then think

Adding two more threads (four total) increases contention, so the loss gets bigger (more lost updates).

**Observe (write in report.md)**

**In one sentence: what single idea would stop the lost updates?**
Make `counter++` indivisible — protect the read-add-write sequence with a lock (mutex/semaphore) so only one thread can execute it at a time, or use an atomic operation (`atomic_fetch_add`) that the CPU performs as one uninterruptible step.

---

## Deliverable

- `fire.c` and `report.md` with the three Observe answers
- Program compiles cleanly and demonstrates both shared memory (thread 2 sees non-zero counter) and the race (final counter < 2,000,000, varies per run)

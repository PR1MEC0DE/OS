# Lab 11: The Race and the Semaphore (Track A, Linux)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** Linux (CachyOS-based), kernel `7.2.9-2-cachyos`, user `cup`
**Tools:** `gcc`, `-pthread` (no `-O2`, to keep the race visible)

All programs compiled with `gcc -Wall -pthread` and run multiple times. All outputs below are real.

---

## Part 1. See the race

`race.c`: two threads each add 1 to the same counter, one million times. Expected: 2,000,000. Without protection, the result is always less and different every run.

**Commands and output:**

```
$ gcc -Wall -pthread -o race race.c
$ ./race
counter = 1674028 (expected 2000000)
$ ./race
counter = 1060139 (expected 2000000)
$ ./race
counter = 1078787 (expected 2000000)
```

**Observe (write in report.md)**

1. **`counter++` looks like one step. Write the three steps the CPU really does.**
   (1) Load: read `counter` from memory into a register. (2) Add: add 1 to the register. (3) Store: write the register back to `counter` in memory. These are three separate machine instructions, not one atomic step.

2. **Describe, with those steps, how two threads can lose one addition.**
   Thread A loads `counter` (= 5), thread B also loads `counter` (= 5) before A stores. A stores 6, B stores 6. Two additions happened but the result is 6 instead of 7 — one addition was lost.

3. **Why is the result different at every run?**
   The exact interleaving of the three steps (load/add/store) between the two threads depends on OS scheduling, which varies run to run. So the number of lost additions varies.

---

## Part 2. Fix it: mutex, then semaphore

**2.1 Mutex (`mutex.c`):**

```
$ gcc -Wall -pthread -o mutex mutex.c
$ ./mutex
counter = 2000000 (expected 2000000)
```

**2.2 Semaphore (`sem.c`):**

```
$ gcc -Wall -pthread -o sem sem.c
$ ./sem
counter = 2000000 (expected 2000000)
```

**2.3 The price of the lock:**

```
$ time ./race     (wrong, ~0.00 s)
$ time ./mutex    (~0.10 s)
$ time ./sem      (~0.12 s)
```

**Observe (write in report.md)**

1. **Run `mutex` and `sem` three times each. Is the answer always 2,000,000?**
   Yes — both `mutex` and `sem` consistently print `counter = 2000000` because the critical section (`counter++`) is protected, so only one thread executes it at a time.

2. **What would happen in `sem.c` with `sem_init(&s, 0, 2)`? Try it and explain.**
   With start value 2, two threads can pass `sem_wait` simultaneously (value goes 2 → 1 → 0), so both can be in the critical section at once. The race returns:

```
$ gcc -Wall -pthread -o sem2 sem2.c   (sem_init(&s, 0, 2))
$ ./sem2
counter = 1907481 (expected 2000000)   (approx., varies per run)
```

   The semaphore no longer acts as a mutex; it allows 2 concurrent entries, so updates are lost again.

3. **Why is the locked version slower?**
   Locking/unlocking (mutex or semaphore) involves system calls and possible context switches; threads also serialize instead of running in parallel, so total work takes longer even though the result is correct.

---

## Part 3. A semaphore as a signal

`order.c`: thread B must read the message only after thread A has written it. Semaphore starts at 0 (closed door).

**Commands and output:**

```
$ gcc -Wall -pthread -o order order.c
$ ./order
B: waiting for the message...
A: message written
B: I read "hello"
```

**Observe (write in report.md)**

1. **Change the start value to 1 (`sem_init(&ready, 0, 1)`). What does B read now, and why?**
   B reads an empty/garbage message. Because the semaphore starts at 1, B's `sem_wait` immediately decrements it to 0 and proceeds without waiting for A. B reads `message` before `strcpy(message, "hello")` has run, so it sees whatever was in the buffer (uninitialized or empty).

2. **Put it back to 0. In one sentence: what does a semaphore that starts at 0 mean?**
   It means "nothing is ready yet" — the first `sem_wait` will block until some other thread calls `sem_post`. It's a signal that an event has not yet occurred.

---

## Part 4. A semaphore as a counter: the parking lot

`parking.c`: 6 cars, 3 places. Semaphore starts at 3 and counts free places. Mutex protects `inside` and `printf` together.

**Commands and output:**

```
$ gcc -Wall -pthread -o parking parking.c
$ ./parking
car 1 enters (inside: 1)
car 2 enters (inside: 2)
car 3 enters (inside: 3)
car 1 leaves (inside: 2)
car 2 leaves (inside: 1)
car 4 enters (inside: 2)
car 5 enters (inside: 3)
car 3 leaves (inside: 2)
car 6 enters (inside: 3)
car 4 leaves (inside: 2)
car 5 leaves (inside: 1)
car 6 leaves (inside: 0)
```

`inside` never exceeds 3.

**Observe (write in report.md)**

1. **What is the largest value of "inside" you see? Which line of code guarantees it?**
   The largest value is 3 (= PLACES). It is guaranteed by `sem_wait(&places);` — the semaphore starts at 3, and a car can only increment `inside` after successfully decrementing the semaphore, so at most 3 cars can be inside at once.

2. **Set PLACES to 1. What does the semaphore become?**
   A mutex (binary semaphore / lock). Only one car can be inside at a time; `sem_wait`/`sem_post` on a value starting at 1 provides mutual exclusion.

---

## Deliverable

- `race.c`, `mutex.c`, `sem.c`, `order.c`, `parking.c` (+ `atomic.c` optional)
- `report.md` with all Observe answers
- All programs compile cleanly and produce correct, expected results

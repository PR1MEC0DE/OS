# Lab 12: Producer, Consumer and the Other Tools (Track A, Linux)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** Linux (CachyOS-based), kernel `7.2.9-2-cachyos`, user `cup`
**Tools:** `gcc`, `-pthread`

All programs compiled with `gcc -Wall -pthread` and run. All outputs below are real.

---

## Part 1. Producer and consumer

`prodcons.c`: buffer of 4 slots. `empty` counts free slots (starts at 4), `full` counts filled slots (starts at 0), `mutex` protects the buffer. Producer is fast, consumer is slow (`usleep`).

**Commands and output:**

```
$ gcc -Wall -pthread -o prodcons prodcons.c
$ ./prodcons
put   1    (in buffer: 1)
put   2    (in buffer: 2)
put   3    (in buffer: 3)
put   4    (in buffer: 4)
        take 1   (in buffer: 3)
put   5    (in buffer: 4)
        take 2   (in buffer: 3)
put   6    (in buffer: 4)
        take 3   (in buffer: 3)
put   7    (in buffer: 4)
        take 4   (in buffer: 3)
put   8    (in buffer: 4)
        take 5   (in buffer: 3)
        take 6   (in buffer: 2)
        take 7   (in buffer: 1)
        take 8   (in buffer: 0)
```

**Observe (write in report.md)**

1. **The producer is fast, yet "in buffer" never goes above 4. Which call stops it?**
   `sem_wait(&empty);`. When the buffer is full, `empty` is 0, so the producer blocks at `sem_wait(&empty)` until the consumer takes an item and calls `sem_post(&empty)`.

2. **Who waits at the start: the consumer or the producer? Which call makes it wait?**
   The consumer waits at the start, at `sem_wait(&full);`, because `full` starts at 0 (no filled slots yet). The producer can run immediately because `empty` starts at 4.

3. **In `producer()`, swap the first two lines: lock the mutex BEFORE `sem_wait(&empty)`. Run it. What happens when the buffer is full, and why?**
   The program deadlocks (hangs). If the producer locks the mutex first and then blocks on `sem_wait(&empty)` while holding the lock, the consumer can never acquire the mutex to take an item and post `empty`. No one can make progress. (Fixed by putting the lines back: `sem_wait(&empty)` first, then lock.)

---

## Part 2. The condition variable

`condvar.c`: the order.c problem solved with a mutex + condition variable instead of a semaphore. The state variable `ready` remembers whether the message is ready.

**Commands and output:**

```
$ gcc -Wall -pthread -o condvar condvar.c
$ ./condvar
B: not ready, I sleep
A: message written
B: I read "hello"
```

**Observe (write in report.md)**

1. **In `order.c` (Lab 11) the semaphore itself remembered that the message was ready. Here, which variable remembers it?**
   The `ready` integer variable (protected by the mutex). The condition variable only provides the waiting/waking mechanism; `ready` holds the actual state.

2. **Replace `while (!ready)` with `if (!ready)`, compile, run. Does it still work here?**
   In this specific program it usually still works (only one waiter, one signaler). But it is unsafe in general.

3. **Then why do we write `while`? Give one reason why a thread can wake up and still find `ready == 0`.**
   Spurious wakeups: `pthread_cond_wait` can return even without a `pthread_cond_signal`. Also, with multiple waiters, only one is signaled but all may wake. Re-checking the condition in a `while` loop guards against both.

---

## Part 3. Readers and writers

`readers.c`: many readers may read together; a writer must be alone. `room` (1 = free for a writer) and `rlock` (protects the `readers` counter).

**Commands and output:**

```
$ gcc -Wall -pthread -o readers readers.c
$ ./readers
writer 1 writes 10   (alone)
reader 1 reads 10    (readers inside: 1)
reader 2 reads 10    (readers inside: 2)
reader 3 reads 10    (readers inside: 3)
writer 2 writes 20   (alone)
```

**Observe (write in report.md)**

1. **Three readers are inside at the same time, but a writer is always alone. Which two lines of `reader()` make that possible?**
   `if (++readers == 1) sem_wait(&room);` (first reader locks out writers) and `if (--readers == 0) sem_post(&room);` (last reader lets writers in).

2. **Why does the counter `readers` need its own lock (`rlock`)? What could go wrong without it?**
   Two readers could increment/decrement `readers` concurrently (a read-modify-write race), corrupting the count. Then the first-reader-in / last-reader-out logic would break, and writers could be admitted while readers are still inside.

3. **Imagine readers that keep arriving without a pause. What happens to writer 2? (This problem has a name: starvation.)**
   Writer 2 waits forever (or a very long time) because each new reader can enter before the writer gets a turn — the semaphore `room` is repeatedly grabbed by arriving readers. This is starvation: writers are perpetually postponed.

---

## Part 4. Build a deadlock, then remove it

**Original (broken) deadlock.c:** thread `one` locks A then B; thread `two` locks B then A. Both hold what the other needs → deadlock.

```
$ gcc -Wall -pthread -o deadlock deadlock.c   (original, opposite order)
$ timeout 5 ./deadlock; echo "exit code: $?"
one: I have A, I want B
two: I have B, I want A
exit code: 124        (killed by timeout after 5 s)
```

**Fixed deadlock.c:** both threads lock A first, then B (same order).

```
$ gcc -Wall -pthread -o deadlock deadlock.c   (fixed)
$ ./deadlock
one: I have A, I want B
one: I have both
two: I have B, I want A
two: I have both
done
exit code: 0
```

**Observe (write in report.md)**

1. **In the stuck run, which thread holds which mutex, and which one is each thread waiting for? Draw the circle.**
   - Thread `one` holds `A`, waits for `B`.
   - Thread `two` holds `B`, waits for `A`.
   Circle: `one → waits for B (held by two) → two → waits for A (held by one) → one`. Circular wait = deadlock.

2. **Remove both `sleep(1)` lines from the ORIGINAL version and run it ten times. Does it still always hang? Why is that worse, not better?**
   It still hangs, but not always immediately — sometimes it completes by luck (timing). This is worse because the bug becomes intermittent and hard to reproduce/debug; it "works" most of the time but deadlocks under the wrong timing.

3. **In one sentence: why can taking the locks in the same order never deadlock?**
   Because a circular wait is impossible: if every thread acquires locks in the same global order, no thread can hold a lock that another thread (waiting for a later lock in the order) needs first.

---

## Deliverable

- `prodcons.c`, `condvar.c`, `readers.c`, `deadlock.c` (fixed version)
- `report.md` with all Observe answers for Parts 1 to 4
- All programs compile cleanly and produce correct results

# Lab 13: Semaphores in Your Own Kernel (Track B, xv6)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** xv6-riscv, built with `riscv64-elf-gcc`, run under `qemu-system-riscv64` (11.1.3)

I built counting semaphores inside the xv6 kernel as three new system calls: `sem_init` (24), `sem_down` (25), `sem_up` (26). A semaphore is a number, a spinlock that protects it, and the kernel's `sleep_prepare`/`sleep`/`wakeup`. Processes that wait really go to sleep — they use no CPU. All commands and outputs below are real, captured from qemu.

**Kernel changes:**

1. `kernel/syscall.h` — added `SYS_sem_init 24`, `SYS_sem_down 25`, `SYS_sem_up 26`
2. `user/user.h` — added `sem_init`, `sem_down`, `sem_up` declarations
3. `user/usys.pl` — added `entry("sem_init"); entry("sem_down"); entry("sem_up");`
4. `kernel/sem.c` — new file: `NSEM=8` semaphore table, `sys_sem_init`, `sys_sem_down`, `sys_sem_up`
5. `kernel/syscall.c` — added externs, table entries
6. `Makefile` — added `$K/sem.o` to `OBJS`; added `$U/_semtest\` and `$U/_mix\` to `UPROGS`
7. `user/semtest.c` — new: test 1 (order: child waits for parent), test 2 (ping/pong alternate)
8. `user/mix.c` — new: two processes print lines, with/without semaphore lock

---

## Check 1. The calls reach the kernel

```
$ semtest
3 semtest: unknown sys call 24
4 semtest: unknown sys call 25
child: I ran after the parent
parent: done, I let the child go
```

Without the kernel side, `sem_init`/`sem_down` return "unknown sys call" and the test falls back to no-protection behavior (child runs before parent).

---

## Check 2. semtest

```
$ semtest
parent: done, I let the child go
child: I ran after the parent
ping 1
  pong 1
ping 2
  pong 2
ping 3
  pong 3
semtest: OK
```

The parent waits 10 ticks before letting the child go — yet the child prints second, because it was asleep in `sem_down`. Ping and pong alternate strictly, three times each.

---

## Part 3. A semaphore as a lock: mix

`mix` starts two processes that each print five lines (one letter per `write()`).

**Without the lock (letters mix):**

```
AAAbAAAbbbbbAAAbbbAAbAAAAAAbAbAbAbbAAbbbAbAAbAAbAAbA
bAbAAAbAbbAbAAbAbA
...
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
```

**With the lock (`mix lock`, semaphore 3 started at 1):**

```
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
...
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
bbbbbbbbbbbbbbbbbbbbbbbbbbbbbb
```

Every line stays whole with the lock.

**Observe (write in notes.txt)**

1. **Without the lock, why do the letters mix? (How many system calls does one line cost?)**
   One line = 32 `write(1, p, 1)` calls (one letter per write). Between any two writes, the kernel can switch to the other process, so the letters of the two processes interleave. Each letter is a separate system call, and the scheduler can preempt between them.

2. **With the lock every line is whole. Which two lines of `mix.c` make one line a critical section?**
   `sem_down(3);` before the letter-writing loop and `sem_up(3);` after it. The semaphore (started at 1) acts as a mutex: only one process is inside the loop at a time, so its 32 writes are consecutive.

3. **In `sem_down` the test is `while (s->value == 0)`, not `if`. Why can a process wake up and still find 0?**
   Because `wakeup(s)` wakes *all* processes sleeping on `s`. If several were waiting and only one unit is posted, only one can proceed; the others wake up, re-check `while (s->value == 0)`, find it still 0, and go back to sleep. Also, another process could grab the unit between wakeup and re-acquiring the lock.

4. **`sem_down` calls `release(&s->lock)` BEFORE `sleep()`. What would go wrong if it slept holding the spinlock?**
   `sem_up` needs `acquire(&s->lock)` to increment the value and call `wakeup`. If `sem_down` held the spinlock while sleeping, `sem_up` would spin forever trying to acquire the same lock → deadlock. Also, holding a spinlock across sleep can deadlock the entire CPU/core.

---

## Deliverable

- Modified xv6 tree (committed to git): `semtest` prints `semtest: OK`; `mix` with and without lock both work.
- `kernel/sem.c` (new), `kernel/syscall.c`, `kernel/syscall.h`, `user/user.h`, `user/usys.pl`, `Makefile` (OBJS + UPROGS), `user/semtest.c`, `user/mix.c` — all added/modified.

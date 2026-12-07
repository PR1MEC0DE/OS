# Lab 9: Watching System Calls with strace (Track A, Linux)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** Linux (CachyOS-based), kernel `7.2.9-2-cachyos`, user `cup`
**Tools:** `gcc` (14.x), `strace` 6.8

All commands and outputs below are real, captured on this machine.

---

## Part 1. See the calls of a real command

```
$ strace -f -e trace=openat,read,write,close ls -l
openat(AT_FDCWD, ".", O_RDONLY|O_NONBLOCK|O_CLOEXEC|O_DIRECTORY) = 3
...
write(1, "total 24\n-rw-r--r-- 1 cup cup   ...", 158) = 158
...
```

A simple `ls -l` makes roughly 285 system calls total (counted with `strace -c`), including `prlimit64`, `write`, `ioctl`, `getxattr`, `futex`, `epoll_*`, `mmap`, `munmap`, `brk`, etc.

**Observe (write in report.md)**

**Which system call does `ls` use to print to the screen? To which descriptor does it write?**
`ls` uses `write` to print to the screen, writing to descriptor `1` (stdout). In the strace output: `write(1, "total 24\n...", 158)`.

---

## Part 2. A program that calls the kernel directly

`syscalls.c` uses `open`, `write`, `read`, `close` directly (no `printf` for the file itself).

**Commands and output:**

```
$ gcc -Wall -Wextra -o syscalls syscalls.c
$ ./syscalls
open returned descriptor 3
write sent 14 bytes
read got 14 bytes: hello, kernel
```

Now watching from outside with strace:

```
$ strace -e trace=openat,write,read,close ./syscalls
openat(AT_FDCWD, "note.txt", O_WRONLY|O_CREAT|O_TRUNC, 0644) = 3
write(3, "hello, kernel\n", 14)         = 14
close(3)                                = 0
openat(AT_FDCWD, "note.txt", O_RDONLY)  = 3
read(3, "hello, kernel\n", 63)          = 14
close(3)                                = 0
```

The three C calls become exactly three kernel system calls (plus setup calls for loading libc).

**Observe (write in report.md)**

**The descriptor returned by the first `openat` is 3, not 0, 1, or 2. Why are those three already taken?**
Descriptors 0, 1, and 2 are reserved by convention: `0 = stdin` (standard input), `1 = stdout` (standard output), `2 = stderr` (standard error). They are opened automatically for every process by the shell/runtime. The kernel's `open` always returns the smallest free descriptor number, so the first `open` in this program gets `3`.

---

## Part 3. Count one kind of call

Using `strace -c ls -l` to count all system calls by type:

```
  0.58    0.000002           2         1           prlimit64
  0.29    0.000001           1         1           write
  ...
------ ----------- ----------- --------- --------- ----------------
100.00    0.000342           1       285        25 total
```

`ls -l` makes 285 system calls in total across 25 different types.

---

## Closing synthesis

`strace` makes the boundary between user programs and the kernel visible: every `open`, `read`, `write`, `close` (and dozens of others) is intercepted and printed. A simple `ls` already issues hundreds of system calls. Writing a program that uses `open`/`write`/`read`/`close` directly confirms that these C library wrappers are thin — they map one-to-one onto real kernel system calls. Descriptors 0/1/2 are pre-opened for stdin/stdout/stderr, so the first user file opens at descriptor 3.

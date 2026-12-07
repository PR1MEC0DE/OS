# Lab 8: The Same Calls, Inside Your Own OS (xv6) (Track B)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** xv6-riscv, built with `riscv64-elf-gcc`, run under `qemu-system-riscv64` (11.1.3)

The xv6 tree was cloned from MIT's `xv6-riscv` and modified per the lab sheet. Programs are `user/run.c` and `user/pingpong.c`, registered in the Makefile `UPROGS`. All commands and outputs below are real, captured from qemu.

---

## Part 1. run, inside xv6

`user/run.c` is the xv6 version of Lab 7's `run.c`: fork, exec (becomes `echo`), wait. There is no glibc — only xv6 system calls.

**Commands and output (in qemu):**

```
$ run
parent: my pid is 3
child: my pid is 4
hello from the child
parent: child 4 ended with status 0
```

I also tested exec of `ls` (replacing the args with `{ "ls", 0 }`) and exec of a non-existent program (`nosuchprog`), which prints `exec failed` and exits with status 1.

**Observe (write in notes.md)**

1. **Write the three calls that `run.c` uses in xv6 and the three calls `run.c` used on Linux in Lab 7. What is the same?**
   - xv6: `fork()`, `exec()`, `wait()`
   - Linux: `fork()`, `execlp()`, `waitpid()`
   - What is the same: the three-step pattern — copy yourself (`fork`), replace the process image with another program (`exec`/`execlp`), and wait for the child to finish (`wait`/`waitpid`). The semantics are identical; only the API names and calling conventions differ.

2. **Who prints "hello from the child": the code of `run`, or `echo`?**
   `echo`. After `exec("echo", args)`, the child process is now the `echo` program, so it is `echo`'s code that prints "hello from the child" (echo prints its arguments).

3. **Why is the status 1 here and 127 on Linux?**
   In xv6's `run.c`, after a failed `exec`, the code does `exit(1)`. In Lab 7's Linux `run.c`, after a failed `execlp`, the code does `exit(127)`. The exit status is whatever the program explicitly passes to `exit`; xv6's convention uses 1, Linux shells conventionally use 127 for "command not found".

---

## Part 2. pingpong

`user/pingpong.c`: parent and child talk through two pipes. Parent writes one byte to the child (p2c), child reads it, prints "<pid>: received ping", writes the byte back (c2p), exits. Parent reads it, prints "<pid>: received pong", waits.

**Commands and output (in qemu):**

```
$ pingpong
4: received ping
3: received pong
```

The child's pid (4) prints "received ping" first, then the parent's pid (3) prints "received pong".

**Observe (write in notes.md)**

1. **Why do you need TWO pipes, and not one for both directions?**
   A pipe is one-directional: data written to `p[1]` can only be read from `p[0]` by the other side. To send a byte parent→child and another byte child→parent, you need one pipe for each direction (p2c and c2p). Using one pipe both ways would deadlock because both ends would be trying to read and write the same stream.

2. **Nothing in your code says "wait until the child has replied". Which call makes the parent wait?**
   `read(c2p[0], &b, 1)` in the parent blocks until the child writes a byte to `c2p[1]`. Additionally, `wait(0)` makes the parent wait for the child to exit. The `read` is the synchronization point for the reply byte.

---

## Deliverable

- `user/run.c` and `user/pingpong.c` (compiled into the xv6 disk image via `UPROGS`)
- Makefile updated with `$U/_run\` and `$U/_pingpong\` lines
- Verified in qemu: `run` prints parent/child/hello/status; `pingpong` prints ping then pong

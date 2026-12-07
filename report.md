# Lab 10: Add Your Own System Call: trace (Track B, xv6)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** xv6-riscv, built with `riscv64-elf-gcc`, run under `qemu-system-riscv64` (11.1.3)

I added a new system call `trace` (number 23) to the xv6 kernel. It makes a process print every system call it makes, according to a bitmask. All commands and outputs below are real, captured from qemu.

**Kernel changes (5 files + user program):**

1. `kernel/syscall.h` — added `#define SYS_trace 23`
2. `user/user.h` — added `int trace(int);`
3. `user/usys.pl` — added `entry("trace");`
4. `user/trace.c` — new program: sets the mask on itself, then `exec`s the command
5. `Makefile` — added `$U/_trace\` to `UPROGS`
6. `kernel/proc.h` — added `int trace_mask;` to `struct proc`
7. `kernel/sysproc.c` — added `sys_trace()` handler
8. `kernel/syscall.c` — added `sys_trace` extern, table entry, `syscallnames[]`, and the print lines in `syscall()`
9. `kernel/proc.c` — children inherit the parent's mask (`np->trace_mask = p->trace_mask;`)

---

## Check 1. The number reaches the kernel

```
$ trace 32 grep hello README
3 trace: unknown sys call 23
trace: failed
```

Good news: `trace` ran `ecall` with `a7 = 23` and the kernel received it (complains about unknown sys call 23 because the handler isn't installed yet).

---

## Check 2. trace works

```
$ trace 32 grep hello README
3: syscall read -> 1023
3: syscall read -> 965
3: syscall read -> 453
3: syscall read -> 0
```

The numbers match exactly: `1023 + 965 + 453 = 2441`, the size of `README`, read in three pieces, then `0` for end of file.

---

## Part 3. Play with the mask

The mask is a bit number: bit N on means "print call N". `32 = 2^5`, and `5` is `SYS_read` — hence only `read` calls print.

**3.1 — All the calls (mask `2147483647`, all bits on):**

```
$ trace 2147483647 grep hello README
3: syscall trace -> 0
3: syscall exec -> 3
3: syscall open -> 3
3: syscall read -> 1023
3: syscall read -> 965
3: syscall read -> 453
3: syscall read -> 0
3: syscall close -> 0
```

**3.3 — Only write (mask `65536`, bit 16):**

```
$ trace 65536 echo hi
hi3: syscall write -> 2
3: syscall write -> 1
```

`echo` calls `write` twice: once for `"hi"` (2 bytes), once for `"\n"` (1 byte). The trace line is printed after each `write` returns, so it appears interleaved with `echo`'s output.

**Observe (write in notes.txt)**

1. **In `trace 32 grep hello README` why do you see only `read`, and not `open` or `close`?**
   Because mask `32` has only bit 5 set, and bit 5 is `SYS_read`. `open` (15) and `close` (21) have their bits off in mask 32, so their calls are not printed.

2. **In `forkforkfork`, three different pids print lines. Which line of code from Part 2 makes that possible?**
   `np->trace_mask = p->trace_mask;` in `fork()` (kernel/proc.c) — children inherit the parent's trace mask, so each forked process prints its own calls with its own pid.

3. **In `trace 65536 echo hi` the trace line is printed between "hi" and the new line. Why? (How many times does `echo` call `write`?)**
   `echo` calls `write` twice: `write(1, "hi", 2)` and `write(1, "\n", 1)`. The trace line is printed in `syscall()` *after* the system call function returns (the return value is already in `a0`), so it appears right after `"hi"` is printed but before the newline write completes.

4. **Which mask traces both `open` (15) and `close` (21), and nothing else?**
   Mask = `2^15 + 2^21 = 32768 + 2097152 = 2129920`.

---

## Deliverable

- Modified xv6 tree (committed to git) with `trace` working: `trace 32 grep hello README` prints the read calls with values 1023, 965, 453, 0.
- All mask experiments verified in qemu.

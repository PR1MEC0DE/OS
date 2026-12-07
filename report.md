# Lab 18: A User-Level Thread Switch (Track B, xv6)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** xv6-riscv, built with `riscv64-elf-gcc`, run under `qemu-system-riscv64` (11.1.3)

I built a tiny user-level thread library in xv6: threads are created in user space and switched between by saving/restoring registers (`thread_switch`), exactly like the kernel's `swtch`, but entirely in user code. No kernel changes. All commands and outputs below are real, captured from qemu.

**Files created:**

1. `user/uthread.c` — `struct context` with `ra, sp, s0..s11` (14 fields); `thread_create` sets `ctx.ra = func` and `ctx.sp = top of stack`; `thread_schedule` calls `thread_switch(&old->ctx, &next_thread->ctx)`.
2. `user/uthread_switch.S` — `thread_switch`: saves callee-saved registers of current thread to `a0`, loads them from `a1` for the next thread, then `ret`s into the next thread.
3. `Makefile` — added `$U/_uthread\` to `UPROGS` plus the `_uthread` build rule.

---

## Part 1. The switch

`thread_switch` saves and loads exactly the callee-saved registers (RISC-V convention): `ra`, `sp`, `s0`–`s11`. `thread_create` sets the new thread's `ra` to the thread function and `sp` to the top of its stack (`stack + STACK_SIZE`), so the first `thread_switch` jumps into the function on the right stack.

**3 fields of `struct context`:**

```c
struct context {
   uint64 ra;      // return address
   uint64 sp;      // stack pointer
   uint64 s0;      // callee-saved
   uint64 s1;
   ...
   uint64 s11;
};
```

---

## Part 2. Run it

**Commands and output (in qemu):**

```
$ uthread
thread_a started
thread_b started
thread_c started
thread_c 0
thread_a 0
thread_b 0
thread_c 1
thread_a 1
thread_b 1
thread_c 2
thread_a 2
thread_b 2
...
thread_c 99
thread_a 99
thread_b 99
thread_c: exit after 100
thread_a: exit after 100
thread_b: exit after 100
thread_schedule: no runnable threads
```

Three threads take turns in round-robin order (c, a, b, c, a, b, …), each counting to 99, then exit cleanly.

**Observe (write in notes.txt)**

**What exactly does `thread_switch` save and load? Why is `ra` the register that makes execution continue in the other thread?**
`thread_switch` saves all callee-saved registers of the current thread (`ra, sp, s0–s11`) into the old thread's `context`, then loads the same registers from the new thread's `context`. `ra` holds the return address. When `thread_switch` executes `ret` at the end, it jumps to the *new* thread's `ra` — which was set to the thread function in `thread_create` (for the first switch) or to the point after `thread_yield` (for subsequent switches). So `ret` transfers control into the other thread, resuming it exactly where it left off. `sp` is also loaded so the new thread uses its own stack.

---

## Deliverable

- `user/uthread.c`, `user/uthread_switch.S`, Makefile (UPROGS + build rule)
- `uthread` runs in qemu: threads take turns counting to 99 and exit cleanly
- `notes.txt` with the Observe answer

// user/uthread_switch.S: user-level thread context switch for xv6 (Lab 18).
// Saves the callee-saved registers of the current thread (a0) and loads
// those of the next thread (a1), then returns into the next thread.

        .globl thread_switch
thread_switch:
        sd ra, 0(a0)     # save current thread's ra
        sd sp, 8(a0)     # save current thread's sp
        sd s0, 16(a0)
        sd s1, 24(a0)
        sd s2, 32(a0)
        sd s3, 40(a0)
        sd s4, 48(a0)
        sd s5, 56(a0)
        sd s6, 64(a0)
        sd s7, 72(a0)
        sd s8, 80(a0)
        sd s9, 88(a0)
        sd s10, 96(a0)
        sd s11, 104(a0)
        ld ra, 0(a1)     # load next thread's ra
        ld sp, 8(a1)     # load next thread's sp
        ld s0, 16(a1)
        ld s1, 24(a1)
        ld s2, 32(a1)
        ld s3, 40(a1)
        ld s4, 48(a1)
        ld s5, 56(a1)
        ld s6, 64(a1)
        ld s7, 72(a1)
        ld s8, 80(a1)
        ld s9, 88(a1)
        ld s10, 96(a1)
        ld s11, 104(a1)
        ret              # return into the next thread (via its ra)

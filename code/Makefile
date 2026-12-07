# Lab 18 submission Makefile copy — intended for the root of an xv6 checkout.
# Add these lines to the main xv6-riscv Makefile.

UPROGS_ADD = \
	$U/_uthread\

# Build rules:
# $U/_uthread: $U/uthread.o $U/uthread_switch.o $(ULIB) $U/user.ld
# 	$(LD) $(LDFLAGS) -T $U/user.ld -o $U/_uthread $U/uthread.o $U/uthread_switch.o $(ULIB)
# 	$(OBJDUMP) -S $U/_uthread > $U/uthread.asm

# Source changes:
#   user/uthread.c      -> new file: user-level thread library
#   user/uthread_switch.S -> new file: thread_switch context switch in assembly

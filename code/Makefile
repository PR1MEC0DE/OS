# Lab 10 submission Makefile copy — intended for the root of an xv6 checkout.
# Add these lines to the main xv6-riscv Makefile.

UPROGS_ADD = \
	$U/_trace\

# Kernel files to add to OBJS:
#   $K/sysproc.o   (sys_trace is added to sysproc.c)
# Kernel source changes:
#   kernel/syscall.h  -> add #define SYS_trace 23
#   kernel/syscall.c  -> add sys_trace extern, table entry, syscallnames[], print lines
#   kernel/proc.h     -> add int trace_mask to struct proc
#   kernel/proc.c     -> np->trace_mask = p->trace_mask; in fork()
#   kernel/sysproc.c  -> add sys_trace() function
# User files:
#   user/user.h       -> add int trace(int);
#   user/usys.pl      -> add entry("trace");
#   user/trace.c      -> new program

# Build rule:
# $U/_trace: $U/trace.o $U/ulib.o $U/usys.o $U/printf.o $U/umalloc.o
# 	$(LD) $(LDFLAGS) -T $U/user.ld -o $U/_trace $U/trace.o $U/ulib.o $U/usys.o $U/printf.o $U/umalloc.o

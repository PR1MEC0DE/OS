# Lab 13 submission Makefile copy — intended for the root of an xv6 checkout.
# Add these lines to the main xv6-riscv Makefile.

UPROGS_ADD = \
	$U/_semtest\
	$U/_mix\

# Kernel files to add to OBJS:
#   $K/sem.o
# Kernel source changes:
#   kernel/syscall.h  -> add SYS_sem_init 24, SYS_sem_down 25, SYS_sem_up 26
#   kernel/syscall.c  -> add sem_* externs, table entries
#   kernel/sem.c      -> new file: semaphore implementation
# User files:
#   user/user.h       -> add sem_init, sem_down, sem_up declarations
#   user/usys.pl      -> add entry("sem_init"); entry("sem_down"); entry("sem_up");
#   user/semtest.c    -> new test program
#   user/mix.c        -> new test program

# Build rules:
# $K/sem.o: kernel/sem.c
# 	$(CC) $(CFLAGS) -c -o $K/sem.o kernel/sem.c
# $U/_semtest: $U/semtest.o $U/ulib.o $U/usys.o $U/printf.o $U/umalloc.o
# 	$(LD) $(LDFLAGS) -T $U/user.ld -o $U/_semtest $U/semtest.o $U/ulib.o $U/usys.o $U/printf.o $U/umalloc.o
# $U/_mix: $U/mix.o $U/ulib.o $U/usys.o $U/printf.o $U/umalloc.o
# 	$(LD) $(LDFLAGS) -T $U/user.ld -o $U/_mix $U/mix.o $U/ulib.o $U/usys.o $U/printf.o $U/umalloc.o

# Lab 12 submission Makefile copy — builds all Lab 12 programs.
# Compile: gcc -Wall -pthread -o <name> <name>.c

PROGS = prodcons condvar readers deadlock

all: $(PROGS)

prodcons: prodcons.c
	gcc -Wall -pthread -o prodcons prodcons.c

condvar: condvar.c
	gcc -Wall -pthread -o condvar condvar.c

readers: readers.c
	gcc -Wall -pthread -o readers readers.c

deadlock: deadlock.c
	gcc -Wall -pthread -o deadlock deadlock.c

clean:
	rm -f $(PROGS)

.PHONY: all clean

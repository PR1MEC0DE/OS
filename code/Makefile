# Lab 11 submission Makefile copy — builds all Lab 11 programs.
# Compile WITHOUT -O2 (the optimizer would hide the race of Part 1).
# Use: gcc -Wall -pthread -o <name> <name>.c

PROGS = race mutex sem order parking atomic

all: $(PROGS)

race: race.c
	gcc -Wall -pthread -o race race.c

mutex: mutex.c
	gcc -Wall -pthread -o mutex mutex.c

sem: sem.c
	gcc -Wall -pthread -o sem sem.c

order: order.c
	gcc -Wall -pthread -o order order.c

parking: parking.c
	gcc -Wall -pthread -o parking parking.c

atomic: atomic.c
	gcc -Wall -pthread -o atomic atomic.c

clean:
	rm -f $(PROGS)

.PHONY: all clean

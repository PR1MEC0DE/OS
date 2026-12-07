# Lab 7 submission Makefile copy — builds all Lab 7 programs.
# Compile each: gcc -Wall -Wextra -o <name> <name>.c

PROGS = run zombie redirect pipeline pipeline3

all: $(PROGS)

run: run.c
	gcc -Wall -Wextra -o run run.c

zombie: zombie.c
	gcc -Wall -Wextra -o zombie zombie.c

redirect: redirect.c
	gcc -Wall -Wextra -o redirect redirect.c

pipeline: pipeline.c
	gcc -Wall -Wextra -o pipeline pipeline.c

pipeline3: pipeline3.c
	gcc -Wall -Wextra -o pipeline3 pipeline3.c

clean:
	rm -f $(PROGS)

.PHONY: all clean

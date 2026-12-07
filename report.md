# Lab 7: Three Small Programs: Processes, Redirection, a Pipe (Track A, Linux)

**Student:** Boltunov Igor  **Group:** FAF-241
**System:** Linux (CachyOS-based), kernel `7.2.9-2-cachyos`, user `cup`

All programs compiled with `gcc -Wall -Wextra` and run on this machine. The commands and outputs below are real.

---

## Part 1. fork + exec + wait

`run.c` does what the shell does for `ls -l`: fork (copy), exec (become ls), wait (parent waits).

**Commands and output:**

```
$ gcc -Wall -Wextra -o run run.c
$ ./run
parent: my PID is 105582
child:  my PID is 105583, my parent is 105582
total 40
-rw-r--r-- 1 cup cup  1330 Dec  7 15:18 pipeline3.c
-rw-r--r-- 1 cup cup  1010 Dec  7 15:18 pipeline.c
-rw-r--r-- 1 cup cup   703 Dec  7 15:18 redirect.c
-rwxr-xr-x 1 cup cup 16496 Dec  7 15:21 run
-rw-r--r-- 1 cup cup   908 Dec  7 15:21 run.c
-rw-r--r-- 1 cup cup  1000 Dec  7 15:21 zombie.c
parent: child 105583 ended with status 0
```

**Observe (write in report.md)**

1. **Why is `perror("exec")` printed only with `nosuchprog`?**
   Because `execlp` replaces the current process image with the new program. If it succeeds, `perror("exec")` is never reached (the code after it no longer runs — the process is now `ls` or `date`). If `execlp` fails (program not found), it returns -1 and execution continues to `perror("exec")`, which prints "No such file or directory", then `exit(127)`.

2. **Which number does the child print as "my parent", and whose PID is it?**
   The child prints the parent's PID (e.g. `105582`). It is the PID of the `run` process itself, because `fork` copies the process and `getppid()` in the child returns the creator's PID.

3. **What status does the parent see with `ls`, and what status with `nosuchprog`?**
   With `ls`: `waitpid` returns status 0 (child exited normally with `exit(0)` after `ls` finished). With `nosuchprog`: the child calls `exit(127)` after `perror("exec")`, so the parent sees status 127 (`WEXITSTATUS(status) == 127`).

---

## Part 2. A zombie, on purpose

`zombie.c` is `run.c` with `sleep(20);` inserted before `waitpid`. The parent sleeps for 20 seconds while the child has already exited — the child becomes a zombie.

**Commands and output:**

```
$ gcc -Wall -Wextra -o zombie zombie.c
$ ./zombie > /dev/null &
$ sleep 2; ps -o pid,ppid,stat,cmd
 105917  105908 S<   ./zombie
 105918  105917 Z<   [ls] <defunct>
```

After 20 seconds, the parent calls `waitpid` and the zombie disappears:

```
$ ps -o pid,ppid,stat,cmd   (after 20 s)
(no [ls] <defunct> line remains)
```

**Observe (write in report.md)**

1. **Which letter does `ls` have in the STAT column, and what does it mean?**
   `Z` — zombie. The process has terminated but has not been waited for by its parent; it still occupies a slot in the process table (holding its exit status) until the parent calls `wait`/`waitpid`.

2. **After 20 seconds, is the `[ls] <defunct>` line still there? Which line of `zombie.c` made it disappear?**
   No, it is gone. The line `waitpid(pid, &status, 0);` (the one right after `sleep(20);`) reaps the child, collecting its exit status and removing the zombie from the process table.

---

## Part 3. Redirection: `ls -l > out.txt`

`redirect.c` forks; in the child it closes descriptor 1 (stdout), opens `out.txt` (which gets the smallest free descriptor, 1), then runs `ls`. `ls` writes to descriptor 1, which is now the file.

**Commands and output:**

```
$ gcc -Wall -Wextra -o redirect redirect.c
$ ./redirect
open gave descriptor 1
done: the listing is in out.txt
$ head -3 out.txt
total 60
-rw-r--r-- 1 cup cup     0 Dec  7 15:21 out.txt
-rw-r--r-- 1 cup cup  1330 Dec  7 15:21 pipeline3.c
```

**Observe (write in report.md)**

1. **Which number did `open` give, and why exactly that one?**
   `1`. Because the child closed descriptor 1 first, so 1 is the smallest free file-descriptor number; `open` always returns the lowest available number.

2. **`ls` was not changed at all. Why does its listing not appear on the screen?**
   Because the child's descriptor 1 (stdout) now points to `out.txt` instead of the terminal. `ls` writes to descriptor 1 as usual, but the bytes go into the file, not the screen.

3. **To redirect the errors instead (like `2> err.txt`), which descriptor would you close before `open`?**
   Descriptor 2 (stderr). Close 2, then `open("err.txt", ...)` will get descriptor 2, and any diagnostics written to stderr go into the file.

---

## Part 4. A pipe: `ls /etc | wc -l`

`pipeline.c` builds the pipe by hand: one `pipe()`, two `fork`s. In `ls`, descriptor 1 becomes `p[1]` (write end). In `wc`, descriptor 0 becomes `p[0]` (read end). `dup` copies a descriptor into the smallest free number.

**Commands and output:**

```
$ gcc -Wall -Wextra -o pipeline pipeline.c
$ ./pipeline
242
$ ls /etc | wc -l
242
```

The two numbers match. I also wrote `pipeline3.c` for `ls /usr/bin | grep x | wc -l` (two pipes, three children):

```
$ gcc -Wall -Wextra -o pipeline3 pipeline3.c
$ ./pipeline3
555
$ ls /usr/bin | grep x | wc -l
555
```

**Observe (write in report.md)**

1. **Did `./pipeline` and `ls /etc | wc -l` give the same number?**
   Yes — both printed `242`.

2. **After commenting out `close(p[1]);` in the parent, which child never ends, `ls` or `wc`?**
   `wc` never ends. The parent still holds the write end `p[1]` open, so `wc`'s read end never sees end-of-file; `wc` keeps waiting for more input.

3. **Why, in one sentence: what is `wc` waiting for?**
   `wc` is waiting for the write end of the pipe to be closed by all processes (EOF), which never happens because the parent never closes `p[1]`.

---

## Closing synthesis

In Lab 7 I reproduced, in C, what the shell does: `fork` copies a process, `exec` replaces it with a new program, `wait` reaps a finished child, file descriptors can be redirected (stdout → file), and pipes connect the stdout of one process to the stdin of another. All four programs compile cleanly with `gcc -Wall -Wextra` and produce the expected results.

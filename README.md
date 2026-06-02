# command-line-friendly-kotlin-koans

Fork of <https://github.com/Kotlin/kotlin-koans-edu>

These command line friendly Kotlin Koans are 42 exercises that you can do to
learn Kotlin syntax and concepts. Each Koan is an incomplete code file - you
need to finish the code so that the unit tests pass. The included Makefile
will help you quickly get the dependencies to run the tests through the command
line interface (shell).

This repo is for you if:

- You want to learn Kotlin **fast** *without any bullshit*.
- You write code using a text editor and the command line interface.

Also, after you've fetched the dependencies, you can **work offline**.

![](https://www.sekinfo.org/img/command-line-friendly-kotlin-koans.gif)

## Quick install

1. Clone this repo.

2. Download dependencies (`kotlinc`, `junit-platform-console-standalone`) using:

    ```
    make deps
    ```

    Note that if `kotlinc` is already on your `$PATH`, its download will be skipped.

You may want to save an offline copy of the Kotlin Language Documentation in
PDF format, as it is referenced in the koans. See
<https://kotlinlang.org/docs/kotlin-pdf.html> (direct link:
<https://kotlinlang.org/docs/kotlin-reference.pdf>).

## Solving koans

1. Read the instructions in `koans/NN_name/task.md`.

2. Edit the Kotlin code in `koans/NN_name/src/`.

3. Run the koans in order (stops at the first failing koan and prints its `task.md`):

    ```
    make test

    # force running all koans (ignore cache)
    make test RUN_ALL=1

    # caching notes:
    # - by default we skip koans that already passed and whose src/test haven't changed
    # - the runner drops a per-koan stamp file when a koan passes: koans/NN_name/.test-ok
    ```

    To run a single koan only:

    ```
    make test KOAN=koans/00_hello_world
    ```

4. Compare your solution with the canonical one (from within a koan directory):

    ```
    diff src/Task.kt soln/Task.kt
    ```

    For some koans you can find an alternate solution in "soln2", which tries
    to improve upon the original solution.

## Dependencies

It's probable that `make deps` will get you all the dependencies you need. This
will download the Kotlin compiler and the JUnit runner.

The Makefile itself needs:

- GNU make
- curl
- java compiler (java-1.8.0-openjdk-devel or higher)

The script to generate the command line friendly koans (`make-koans.py`) needs:

- python3
- python3-yaml

### More options for installing the dependencies

#### Kotlin compiler

Other options for installing the Kotlin compiler `kotlinc` are here:
<https://kotlinlang.org/docs/command-line.html>.

Also note that if you use `make deps` to download `kotlinc`, you can move the
resulting directory "kotlin/kotlinc" to a convenient place and put it on your
`$PATH`. This lets you use `kotlinc` from anywhere. For example:

```
mkdir -p /opt
mv kotlin/kotlinc /opt/
export PATH=/opt/kotlinc/bin/:$PATH
```

#### JUnit

You can compile `junit-platform-console-standalone` from the sources:
<https://github.com/junit-team/junit5>.

You can specify the environment variable `JUNIT` as the path to the
`junit-platform-console-standalone` jar file if you choose to compile or if it
is already installed at another location. The root Makefile will use this jar
file to run the tests.

If you have installed the Kotlin compiler and JUnit through other means, you
can skip running `make deps` and go straight to solving the koans!

## Re-generating command line friendly koans

In the event that more koans are added to the original repo
(<https://github.com/Kotlin/kotlin-koans-edu>), this repo can be rebased on the
new version and the command line friendly koans can be regenerated with:

```
make koans
```

This will execute the script `make-koans.py`, (needs python3, python3-yaml). It
will create the "koans" directory.

# command-line-friendly-kotlin-koans

Fork of <https://github.com/Kotlin/kotlin-koans-edu>

These command line friendly Kotlin Koans are 42 exercises that you can do to
learn Kotlin syntax and concepts. Each Koan is an incomplete code file - you
need to finish the code so that the unit tests pass. The included Gradle build
lets you run everything from the command line quickly and incrementally.

This repo is for you if:

- You want to learn Kotlin **fast** *without any bullshit*.
- You write code using a text editor and the command line interface.

Also, after you've fetched the dependencies, you can **work offline**.

![](https://www.sekinfo.org/img/command-line-friendly-kotlin-koans.gif)

## Quick install

1. Clone this repo.

2. Download the Gradle distribution (via the Gradle Wrapper):

    ```
    ./gradlew --version
    ```

3. Run the koans:

    ```
    ./gradlew test

    # (optional) suppress Gradle's "Problems report" HTML link
    ./gradlew test --no-problems-report

    # (optional) suppress Gradle deprecation warning footer
    ./gradlew test --warning-mode=none
    ```

You may want to save an offline copy of the Kotlin Language Documentation in
PDF format, as it is referenced in the koans. See
<https://kotlinlang.org/docs/kotlin-pdf.html> (direct link:
<https://kotlinlang.org/docs/kotlin-reference.pdf>).

## Solving koans

1. Read the instructions in `koans/NN_name/task.md`.

2. Edit the Kotlin code in `koans/NN_name/src/`.

3. Run the koans in order (stops at the first failing koan and prints its `task.md`):

    ```
    ./gradlew test

    # force re-running tasks (ignore Gradle up-to-date checks)
    ./gradlew test --rerun-tasks
    ```

    To run a single koan only:

    ```
    ./gradlew :koans:00_hello_world:test
    ```

    Colour output controls (for printed `task.md`):

    ```
    TASK_MD_COLOR=auto   ./gradlew test  # default
    TASK_MD_COLOR=always ./gradlew test
    TASK_MD_COLOR=never  ./gradlew test
    ```

4. Compare your solution with the canonical one (from within a koan directory):

    ```
    diff src/Task.kt soln/Task.kt
    ```

    For some koans you can find an alternate solution in "soln2", which tries
    to improve upon the original solution.

## Dependencies

Dependencies are managed by Gradle and downloaded from Maven Central on demand
(Kotlin + JUnit). After the first successful download you can usually work
offline using Gradle’s local caches.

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

If you need to see which dependencies are in use, run:

```
./gradlew dependencies
```

## Re-generating command line friendly koans

In the event that more koans are added to the original repo
(<https://github.com/Kotlin/kotlin-koans-edu>), this repo can be rebased on the
new version and the command line friendly koans can be regenerated with:

```
./gradlew koans
```

This will execute the script `make-koans.py`, (needs python3, python3-yaml). It
will create the "koans" directory.

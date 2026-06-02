# Copilot instructions for this repository

This repo is **command-line-friendly Kotlin Koans**: each koan is a self-contained mini-project where you edit Kotlin sources until the JUnit tests pass.

## Build / test commands (authoritative)

There is **no dedicated lint task** configured in this repository.

### One-time deps (repo root)

```sh
./gradlew --version
```

This downloads the Gradle distribution (via the Gradle Wrapper). Dependencies (Kotlin + JUnit)
are downloaded from Maven Central automatically when you run tests.

### Run koans (show first failure)

From repo root:

```sh
./gradlew test

# (optional) suppress Gradle's "Problems report" HTML link
./gradlew test --no-problems-report

# (optional) suppress Gradle deprecation warning footer
./gradlew test --warning-mode=none
```

This runs koans in order and stops at the first failing koan, printing that koan’s `task.md` so you know what to fix next.

To run a single koan only:

```sh
./gradlew :koans:00_hello_world:test
```

Colour output controls (for printed `task.md`):

```sh
TASK_MD_COLOR=auto   ./gradlew test  # default
TASK_MD_COLOR=always ./gradlew test
TASK_MD_COLOR=never  ./gradlew test
```

### Run a single test (class or method)

From repo root:

```sh
# Run one test class (within a specific koan)
./gradlew :koans:00_hello_world:test --tests TestStart

# Run one test method
./gradlew :koans:00_hello_world:test --tests TestStart.testOk
```

## High-level architecture (how a koan runs)

Each koan directory under `koans/NN_name/` follows the same pattern:

- `src/` — Kotlin code you are meant to edit (often `src/Task.kt`, sometimes with extra files like `Shop.kt`).
- `test/` — JUnit 4 tests (e.g. `org.junit.Test`, `org.junit.Assert`).
- `soln/` — canonical solution snapshot of the `src/` files (for comparison).
- `soln2/` — optional alternate solution for some koans.

Test execution pipeline (per koan):

1. Build the shared helper jar from `util/src/`.
2. Compile the koan’s `src/` and `test/` with the Kotlin Gradle plugin.
3. Run JUnit 4 tests via the JUnit Vintage engine under the JUnit Platform.

## Key conventions specific to this repo

- **Work in `src/` only when solving**: tests assert on function names/signatures; avoid changing public signatures unless the task explicitly says so.
- **`soln/` is reference, not a target**: don’t “fix” failing tests by editing `soln/`.
- Many tasks start with `TODO()` placeholders; replace only the placeholder expression(s) while preserving surrounding structure unless necessary.
- To compare your solution with the canonical one (from within a koan directory):

  ```sh
  diff src/Task.kt soln/Task.kt
  ```

## Regenerating koans

Repo root provides:

```sh
./gradlew koans
```

This runs `./make-koans.py`, which generates a fresh `koans/` tree.

Important details from `make-koans.py`:
- It expects the upstream course metadata files (e.g. `course-info.yaml` / `lesson-info.yaml`) to be present at repo root.
- It calls `os.mkdir("koans")`, so it will fail if `koans/` already exists.

# Copilot instructions for this repository

This repo is **command-line-friendly Kotlin Koans**: each koan is a self-contained mini-project where you edit Kotlin sources until the JUnit tests pass.

## Build / test commands (authoritative)

There is **no dedicated lint task** configured in this repository.

### One-time deps (repo root)

```sh
make deps
```

Downloads:
- Kotlin compiler under `kotlin/` (unless `kotlinc` is already on `$PATH`)
- `junit-platform-console-standalone` under `junit/`

### Run koans (show first failure)

From repo root:

```sh
make test
```

This runs koans in order and stops at the first failing koan, printing that koan’s `task.md` so you know what to fix next.

Caching (skip koans that have already passed and whose sources haven’t changed):

```sh
make test
make test RUN_ALL=1  # force running everything
```

The runner writes a stamp file per koan when it passes: `koans/NN_name/.test-ok`.


To run a single koan only:

```sh
make test KOAN=koans/00_hello_world
```

Colour output controls:

```sh
make test TASK_MD_COLOR=auto    # default
make test TASK_MD_COLOR=always
make test TASK_MD_COLOR=never
```

### Run a single test (class or method)

Koans are executed via the JUnit Platform Console (with the **junit-vintage** engine for JUnit 4 tests).

First, compile the koan (from repo root):

```sh
make test KOAN=koans/00_hello_world  # compiles main.jar then runs all tests in that koan
```

Then (optionally) select a single test:

```sh
# Run one test class
java -jar junit/*.jar execute \
  -classpath koans/00_hello_world/main.jar:util/src/koans-util.jar \
  --disable-banner \
  --include-engine=junit-vintage \
  --select-class TestStart

# Run one test method
java -jar junit/*.jar execute \
  -classpath koans/00_hello_world/main.jar:util/src/koans-util.jar \
  --disable-banner \
  --include-engine=junit-vintage \
  --select-method TestStart#testOk
```

Notes:
- Override the JUnit Console jar path if needed:
  `make test JUNIT=/path/to/junit-platform-console-standalone.jar`
- `KOTLINC` is resolved from `$PATH` first; otherwise the repo-local compiler under `kotlin/` is used.

## High-level architecture (how a koan runs)

Each koan directory under `koans/NN_name/` follows the same pattern:

- `src/` — Kotlin code you are meant to edit (often `src/Task.kt`, sometimes with extra files like `Shop.kt`).
- `test/` — JUnit 4 tests (e.g. `org.junit.Test`, `org.junit.Assert`).
- `soln/` — canonical solution snapshot of the `src/` files (for comparison).
- `soln2/` — optional alternate solution for some koans.

Test execution pipeline (per koan):

1. Build a tiny shared helper jar: `util/src/koans-util.jar` (compiled from `util/src/*.kt`).
2. Compile `src/` + `test/` into `main.jar` using `kotlinc` with:
   - `-include-runtime` (bundles Kotlin runtime)
   - classpath including JUnit console jar + `koans-util.jar`
3. Run JUnit Platform Console with `--scan-classpath` and `--include-engine=junit-vintage`.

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
make koans
```

This runs `./make-koans.py`, which generates a fresh `koans/` tree.

Important details from `make-koans.py`:
- It expects the upstream course metadata files (e.g. `course-info.yaml` / `lesson-info.yaml`) to be present at repo root.
- It calls `os.mkdir("koans")`, so it will fail if `koans/` already exists.

# Bazeling

Learn Bazel by fixing small broken builds, in the spirit of
[ziglings](https://codeberg.org/ziglings/exercises) and
[rustlings](https://rustlings.rust-lang.org/).

## Getting started

You need [Bazelisk](https://github.com/bazelbuild/bazelisk) (installed as `bazel`).
`.bazelversion` pins Bazel 9.3.3.

```sh
bazel run //:bazeling
```

The runner checks the exercises in `exercises/` in order and stops at the first one that isn't solved.
It prints Bazel's own error and a hint. Edit the files in that exercise's directory, then run the command again.
Each exercise explains its topic in a comment at the top of the file.

Leave everything below `# ---- Do not edit below this line ----` alone: that is the check.

| Command | Effect |
|---|---|
| `bazel run //:bazeling` | Continue from where you stopped (saved in `.progress.txt`) |
| `bazel run //:bazeling -- --n 42` | Check only exercise 42 |
| `bazel run //:bazeling -- --start 42` | Check from exercise 42 onward |
| `bazel run //:bazeling -- --reset` | Forget progress and start over |

Stuck? `solutions/` has a solved copy of every file you are meant to edit.

## Chapters

| Exercises | Topic |
|---|---|
| 001-010 | First BUILD files: targets, genrule, filegroup, make variables |
| 011-020 | Packages and labels: visibility, glob, alias, exports_files |
| 021-028 | genrule in depth: tools, execpath, test_suite, tags |
| 029-040 | The Starlark language |
| 041-048 | Macros, legacy and symbolic |
| 049-065 | Writing rules: actions, attributes, executables, tests, runfiles |
| 066-073 | Providers and depsets |
| 074-082 | Configuration: select, build settings, platforms, transitions |
| 083-086 | Aspects |
| 087-092 | bazel query and cquery |
| 093-100 | Modules: bazel_dep, overrides, repository rules, extensions, .bazelrc |

Exercises 001-092 use only rules built into Bazel. Exercises 093-100 are their own small workspaces and fetch modules such as `rules_shell` and `rules_cc` from the Bazel Central Registry, so they need network access the first time.

## For maintainers

`tools/verify.sh [FIRST [LAST]]` checks that every exercise fails as shipped and passes once `solutions/` is copied over it.

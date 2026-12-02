Exercise 090: filtering by rule kind.

kind(pattern, set) keeps the members of a set whose rule kind matches the
regular expression: genrule, filegroup, cc_library... Source files have the
kind "source file". Queries nest, so kind("genrule", deps(x)) means "only the
genrules among x's dependencies". Handy for "list every test under this
directory" or "which binaries does this change affect?".

The graph is the package from exercise 087 (see its BUILD.bazel).
Goal: print only the filegroups that :app depends on.

Edit answer.query: one expression, no # comments. Then run: bazel run //:bazeling

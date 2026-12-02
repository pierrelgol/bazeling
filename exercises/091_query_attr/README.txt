Exercise 091: filtering by attribute value.

attr(name, pattern, set) keeps the targets whose attribute matches a regular
expression. For a list attribute such as tags, one matching entry is enough.
That is how people find "every target tagged manual" or "every rule that
still sets a visibility of public".

The graph is the package from exercise 087 (see its BUILD.bazel).
Goal: print the targets under :app that are tagged "slow".

Edit answer.query: one expression, no # comments. Then run: bazel run //:bazeling

Exercise 087: dependencies, and set arithmetic.

deps(x) is x plus everything x needs, source files included. Query results
are sets, so they combine: A union B, A intersect B, A except B. For instance
deps(//exercises/087_query_deps:lib_a) intersect deps(//exercises/087_query_deps:lib_b)
is what the two share.

Goal: print :lib_b and everything it needs, but only things from THIS
workspace. Every genrule quietly depends on a setup script from Bazel's own
@bazel_tools repository. query shows such implicit deps, and its label is an
internal detail that may change between Bazel versions, so expected.txt
leaves it out.

Edit answer.query: one expression, no # comments (the runner hands the file to
bazel query as is). Then run: bazel run //:bazeling

Exercise 089: "WHY does this depend on that?"

Every large repo has a target that drags in something nobody wants.
somepath(from, to) prints one chain of dependencies leading from one to the
other, and with it the culprit. allpaths(from, to) prints every chain.

The graph is the package from exercise 087 (see its BUILD.bazel).
Goal: explain why //exercises/087_query_deps:app depends on :util.

Edit answer.query: one expression, no # comments. Then run: bazel run //:bazeling

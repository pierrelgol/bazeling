Exercise 088: reverse dependencies. deps() looks down the graph, rdeps() looks up.

rdeps(universe, targets) answers: of everything in the universe, which
targets depend (directly or not) on these ones? It is the "if I change core,
what do I have to rebuild and retest?" question, which is the question
behind every sane CI. The universe matters: in a huge repo you never want to
look at everything, only at the part you care about.

The graph is the package from exercise 087 (see its BUILD.bazel).
Goal: print :core and everything above it, looking only inside what
//exercises/087_query_deps:app depends on.

Edit answer.query: one expression, no # comments. Then run: bazel run //:bazeling

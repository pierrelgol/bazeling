Exercise 092: 'bazel cquery' resolves select() with the current flags, so it
shows only the branch that is really used. 'bazel query' would list both
fast.txt and slow.txt. Read BUILD.bazel next to this file, it has the full story
and the commands to try.

Goal: print only the source files of //exercises/092_cquery that :message
uses by default.
Edit answer.cquery: one expression, no # comments. Then run: bazel run //:bazeling

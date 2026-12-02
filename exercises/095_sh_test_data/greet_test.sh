#!/bin/sh
out=$(./greet world) || { echo "could not run ./greet"; exit 1; }
test "$out" = "Hello, world!" || { echo "unexpected output: $out"; exit 1; }

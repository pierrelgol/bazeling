#!/bin/sh
test "$1" = "bzlmod" || { echo "expected the argument bzlmod, got: $1"; exit 1; }

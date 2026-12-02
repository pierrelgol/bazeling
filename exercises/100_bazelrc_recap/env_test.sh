#!/bin/sh
test "$GREETING" = "HELLO" || { echo "GREETING is '$GREETING', run with the shout config"; exit 1; }

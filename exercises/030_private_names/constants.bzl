# By convention constants are UPPER_CASE. A name that starts with an underscore
# is private to its .bzl file: load() will not hand it to anyone else, and the
# error even pretends it does not exist. Privacy is how a .bzl file keeps its
# helpers (_normalize, _CACHE) from becoming a public API that people depend on.
#
# BUILD.bazel needs this value, so it must not be private.
_VERSION = "9.3.3"

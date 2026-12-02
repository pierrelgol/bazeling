# A macro runs inside the BUILD file that calls it, so one macro can be stamped
# out in many packages. That means it must never assume where it lives: a path
# baked into a macro is a bug waiting for its second caller (it is how "works
# in my package" is born).
#
# where_am_i() writes down the package it was called from, but the path is
# hard-coded. The root BUILD file gets away with it; inner/BUILD.bazel calls the
# same macro and its check fails.
#
# The native module is not only a rule factory: it also has functions that
# ask about the BUILD file currently being evaluated. Find the one that
# returns the package path, and use it instead of the constant.
def where_am_i(name):
    native.genrule(
        name = name,
        outs = [name + ".txt"],
        cmd = "echo 'exercises/042_package_name' > $@",
    )

# Macros. A BUILD file has no functions or loops, so once you catch yourself
# copy-pasting the same three targets, you write a macro: an ordinary Starlark
# function in a .bzl file that declares targets when a BUILD file calls it.
# Think cookie cutter: write the shape once, stamp out as many cookies as you like.
#
# Run it and Bazel says: name 'genrule' is not defined. In a BUILD file the
# built-in rules are global names; in a .bzl file they are not. They hang off
# a special module called "native" instead (native.filegroup, native.glob, ...),
# so a .bzl can only use them if it asks for them by that prefix.
#
# shout() should declare a genrule that writes its text, upper-cased. Fix it.
def shout(name, text):
    native.genrule(
        name = name,
        outs = [name + ".txt"],
        cmd = "echo '" + text.upper() + "' > $@",
    )

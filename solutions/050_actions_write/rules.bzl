# declare_file() only reserves a name: it is a promise that some action will
# create the file. Break the promise and Bazel refuses with "The following files
# have no generating action". (A rule without actions is just a very
# well-organised wish list.)
#
# Actions are how Bazel makes things, and ctx.actions has several kinds. The
# simplest writes a string into a file: it needs no inputs and no shell, just
# the File to create and the text to put in it.
#
# :poem declares its file but never creates it. Make the file contain the line
# "roses are red" followed by a newline; the check compares every byte.
def _poem_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, "roses are red\n")
    return [DefaultInfo(files = depset([out]))]

poem = rule(implementation = _poem_impl)

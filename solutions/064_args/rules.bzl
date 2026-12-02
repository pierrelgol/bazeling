# Building a command line by gluing strings together breaks on the first path
# with a space in it. ctx.actions.args() builds it as data instead:
#   args.add(x)       exactly ONE argument
#   args.add_all(xs)  one argument per element of a list (Files become paths)
# It also expands lazily, so a huge depset costs nothing until the action
# really runs. Pass the object with arguments = [args]; run_shell shows the
# arguments to its command as "$1", "$2", ... and "$@" means all of them.
#
# :joined should concatenate three files. The implementation feeds the whole
# list of sources to the one-argument verb, and Bazel says so ("doesn't accept
# vectorized arguments"). For once the error message nearly tells you the cure.
# Pick the verb that fits a list.

def _join_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    args = ctx.actions.args()
    args.add(out)
    args.add_all(ctx.files.srcs)
    ctx.actions.run_shell(
        inputs = ctx.files.srcs,
        outputs = [out],
        arguments = [args],
        command = 'out="$1"; shift; cat "$@" > "$out"',
    )
    return [DefaultInfo(files = depset([out]))]

join = rule(
    implementation = _join_impl,
    attrs = {"srcs": attr.label_list(allow_files = True)},
)

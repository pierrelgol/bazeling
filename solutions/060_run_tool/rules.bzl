# ctx.actions.run executes a program directly: no shell parsing, just an
# executable and a list of arguments, so spaces and quotes in file names cannot
# bite you. The program usually comes from a label attribute, and that
# attribute has to say two things:
#   - "this label is something runnable" (so ctx.executable.<name> exists), and
#   - which configuration to build it in. A tool runs DURING the build, on the
#     machine doing the building, which is not necessarily the machine your
#     output is for (cross-compiling for a phone, say). Tools are built for
#     the "exec" side, outputs for the "target" side.
#
# Run it and Bazel says: "No attribute 'tool' in executable". The attribute
# exists but is not marked executable. Fix the declaration; tool.sh upper-cases
# a file.
def _shout_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.run(
        executable = ctx.executable.tool,
        arguments = [ctx.file.src.path, out.path],
        inputs = [ctx.file.src],
        outputs = [out],
    )
    return [DefaultInfo(files = depset([out]))]

shout = rule(
    implementation = _shout_impl,
    attrs = {
        "src": attr.label(allow_single_file = True),
        "tool": attr.label(
            default = Label(":tool.sh"),
            allow_single_file = True,
            executable = True,
            cfg = "exec",
        ),
    },
)

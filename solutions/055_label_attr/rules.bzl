# attr.label() is how a rule points at another target: the string "input.txt"
# in a BUILD file becomes a Label resolved against the current package, and
# Bazel checks that it exists. A rule's dependencies are mostly other rules, so
# by default a label attribute accepts only rule targets. Plain source files are
# opt-in, and you choose between the "exactly one file" and "any number of
# files" flavours.
#
# :first passes input.txt, a source file, and Bazel answers "source file
# '//...:input.txt' is misplaced here (expected no files)". The implementation
# reads it as ctx.file.src, a single File. Teach the attribute to accept it.
def _first_line_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.run_shell(
        inputs = [ctx.file.src],
        outputs = [out],
        command = "head -n 1 %s > %s" % (ctx.file.src.path, out.path),
    )
    return [DefaultInfo(files = depset([out]))]

first_line = rule(
    implementation = _first_line_impl,
    attrs = {"src": attr.label(allow_single_file = True, mandatory = True)},
)

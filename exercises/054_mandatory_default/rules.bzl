# Every attribute answers one question: what if the BUILD file says nothing?
# mandatory = True answers "that is an error" (right for things with no sane
# guess, like an input file). default = ... answers "use this" (right for
# knobs, like an output extension). Mixing them up either nags users for no
# reason or lets them forget something essential.
#
# :notes leaves ext out and Bazel says "missing value for mandatory attribute
# 'ext'". Make "txt" the fallback. :page sets ext itself and must still win.
def _report_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + "." + ctx.attr.ext)
    ctx.actions.write(out, "file: %s\n" % out.basename)
    return [DefaultInfo(files = depset([out]))]

report = rule(
    implementation = _report_impl,
    attrs = {"ext": attr.string(mandatory = True)},
)

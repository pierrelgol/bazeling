# Attribute types are checked when the BUILD file is loaded, before your
# implementation runs a single line: attr.int() takes integers, attr.bool()
# True or False, attr.string() strings. Bazel does not helpfully turn 3 into
# "3". That strictness is a feature: a typo costs you a millisecond error now,
# not a failed action after a forty-minute build.
#
# :cheer says times = 3 and Bazel answers "expected value of type 'string' for
# attribute 'times' ... but got 3 (int)". The implementation multiplies a
# string by times, which only works with a number. Fix the declaration.
def _repeat_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    line = ctx.attr.text + "\n"
    if ctx.attr.shout:
        line = line.upper()
    ctx.actions.write(out, line * ctx.attr.times)
    return [DefaultInfo(files = depset([out]))]

repeat = rule(
    implementation = _repeat_impl,
    attrs = {
        "text": attr.string(),
        "times": attr.string(),
        "shout": attr.bool(),
    },
)

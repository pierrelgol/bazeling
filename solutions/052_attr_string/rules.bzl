# Attributes are how a BUILD file talks to your rule: every name = value pair
# in a target is an attribute. attr.string() declares one that takes a string;
# the implementation reads it with ctx.attr.<name>. And a BUILD file can only
# pass attributes the rule declared, which is why a typo in a target is caught
# instantly instead of being silently ignored.
#
# :hi passes who = "Bazel" and Bazel answers "no such attribute 'who' in
# 'greet' rule". The implementation already reads ctx.attr.who; the rule just
# never declared it. Declare it (rule() takes a dict called attrs, from name to
# attribute type).
def _greet_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, "Hello, %s!\n" % ctx.attr.who)
    return [DefaultInfo(files = depset([out]))]

greet = rule(
    implementation = _greet_impl,
    attrs = {"who": attr.string()},
)

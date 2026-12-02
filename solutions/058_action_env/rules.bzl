# attr.string_dict() takes a {string: string} dict: a tidy way for a BUILD file
# to hand a rule several settings at once, such as environment variables.
#
# Now the surprise this exercise is about. Bazel runs actions in an almost
# empty environment: your shell's variables (HOME, USER, the EDITOR you
# lovingly exported) are NOT visible. That is deliberate. A build that quietly
# depended on your laptop's environment would give a different answer on mine,
# and on CI, and nobody could say why.
#
# So an action sees exactly the variables you give it. :hello's command reads
# $GREETING and $AUDIENCE, and the dict arrives in the implementation just
# fine, but it never reaches the command: the file says ", !". Pass the
# settings on to the action (run_shell has a parameter for it).
def _greeter_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.run_shell(
        outputs = [out],
        env = ctx.attr.settings,
        command = "echo \"$GREETING, $AUDIENCE!\" > " + out.path,
    )
    return [DefaultInfo(files = depset([out]))]

greeter = rule(
    implementation = _greeter_impl,
    attrs = {"settings": attr.string_dict()},
)

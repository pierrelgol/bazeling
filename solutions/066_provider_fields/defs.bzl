# A provider is a typed envelope that one rule mails to the rules depending on
# it. provider(fields = ...) declares the layout of the envelope; calling the
# provider symbol with keyword arguments fills one in. Bazel is strict about it:
# a field you did not declare cannot be stuffed in, which beats finding the
# typo six months later.
#
# GreetingInfo declares no fields, yet _greeting_impl tries to put a "message"
# in it, so Bazel answers: "got unexpected field 'message' in call to
# instantiate provider GreetingInfo". Declare the field. (_reveal_impl reads it
# back with the [GreetingInfo] syntax; the next exercise is all about that.)

GreetingInfo = provider(
    doc = "A greeting carried from :greeting to whoever depends on it.",
    fields = {"message": "The text to greet with."},
)

def _greeting_impl(ctx):
    return [GreetingInfo(message = ctx.attr.message)]

greeting = rule(
    implementation = _greeting_impl,
    attrs = {"message": attr.string(mandatory = True)},
)

def _reveal_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, ctx.attr.source[GreetingInfo].message + "\n")
    return [DefaultInfo(files = depset([out]))]

reveal = rule(
    implementation = _reveal_impl,
    attrs = {"source": attr.label(mandatory = True)},
)

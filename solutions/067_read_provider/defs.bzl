# ctx.attr.deps gives you Target objects. A Target is a bag of providers
# (DefaultInfo, your own, ...), and you take one out by indexing the target
# with the provider symbol, as if the bag were a dict keyed by type:
# some_target[SomeInfo]. Very old Bazels let you write target.some_field and
# searched every provider for it; that was removed, which is why you will see
# "Accessing providers via the field syntax on structs is deprecated and removed".
#
# :shout joins the text of its deps and shouts it. It reaches for d.text
# straight on the target. Open the bag first, then read the field.

TextInfo = provider(fields = {"text": "A piece of text."})

def _source_impl(ctx):
    return [TextInfo(text = ctx.attr.text)]

source = rule(
    implementation = _source_impl,
    attrs = {"text": attr.string(mandatory = True)},
)

def _shout_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    words = [d[TextInfo].text for d in ctx.attr.deps]
    ctx.actions.write(out, " ".join(words).upper() + "\n")
    return [DefaultInfo(files = depset([out]))]

shout = rule(
    implementation = _shout_impl,
    attrs = {"deps": attr.label_list()},
)

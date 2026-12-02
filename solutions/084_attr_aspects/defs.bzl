# By default an aspect only visits the target it is attached to. To walk a
# whole graph it must also travel along dependency edges: attr_aspects names
# the attributes to follow (say ["srcs", "data"]), and the aspect runs on each
# target found there FIRST, so the children's results are ready by the time
# the parent is visited. Bottom-up, like a recursive function.
#
# name_aspect reads NamesInfo from the deps of the node it visits, but it
# never travels to them, so they have none: see the error about node :a, the
# first dep it trips over. Tell it which attribute of node holds the edges.

NamesInfo = provider(fields = {"names": "depset of target names"})

def _name_aspect_impl(target, ctx):
    return [NamesInfo(names = depset(
        direct = [target.label.name],
        transitive = [dep[NamesInfo].names for dep in ctx.rule.attr.deps],
    ))]

name_aspect = aspect(
    implementation = _name_aspect_impl,
    attr_aspects = ["deps"],
)

def _node_impl(ctx):
    return [DefaultInfo()]

node = rule(
    implementation = _node_impl,
    attrs = {
        "deps": attr.label_list(),
        "weight": attr.int(default = 1),
    },
)

def _census_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    names = ctx.attr.root[NamesInfo].names.to_list()
    ctx.actions.write(out, "\n".join(sorted(names)) + "\n")
    return [DefaultInfo(files = depset([out]))]

census = rule(
    implementation = _census_impl,
    attrs = {"root": attr.label(mandatory = True, aspects = [name_aspect])},
)

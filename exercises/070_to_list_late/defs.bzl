# depset.to_list() flattens the whole set into a plain list, which throws the
# sharing away. Do it in every node of a big graph and you pay for the same
# flattening over and over. The habit: pass depsets along as depsets, and call
# to_list() once, in the final rule that really needs the elements.
#
# _node_impl flattens too early. The leaf is fine, but its parent then tries to
# use the leaf's list as a transitive part and Bazel complains: "at index 0 of
# transitive, got element of type list, want depset". Notice the error is
# reported for :middle, not for :leaf, which made the mistake. Hand over the
# depset itself.

NamesInfo = provider(fields = {"names": "depset of target names"})

def _node_impl(ctx):
    names = depset(
        direct = [ctx.label.name],
        transitive = [dep[NamesInfo].names for dep in ctx.attr.deps],
    )
    return [NamesInfo(names = names.to_list())]

node = rule(
    implementation = _node_impl,
    attrs = {"deps": attr.label_list()},
)

def _report_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    names = ctx.attr.root[NamesInfo].names.to_list()
    ctx.actions.write(out, "\n".join(sorted(names)) + "\n")
    return [DefaultInfo(files = depset([out]))]

report = rule(
    implementation = _report_impl,
    attrs = {"root": attr.label(mandatory = True)},
)

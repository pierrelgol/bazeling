# A depset hands elements back in an order that YOU pick when you create it
# (the default order is deliberately unspecified, so never rely on it):
#   "preorder":    a node, then its deps, one dependency subtree at a time
#   "postorder":   the deps first, then the node ("build things in this order")
#   "topological": every node before ALL the nodes it depends on, so a shared
#                  dep like :base always comes last (how linkers want libraries)
#
# :app depends on :left and :right, which both depend on :base. Think of
# packing for a trip: :base is the suitcase, so it must go in last, after both
# :left and :right. The report prints "app, left, base, right" right now; the
# suitcase is in the wrong place. Choose the order that guarantees the right one.

NamesInfo = provider(fields = {"names": "depset of target names"})

def _node_impl(ctx):
    names = depset(
        direct = [ctx.label.name],
        transitive = [dep[NamesInfo].names for dep in ctx.attr.deps],
        order = "topological",
    )
    return [NamesInfo(names = names)]

node = rule(
    implementation = _node_impl,
    attrs = {"deps": attr.label_list()},
)

def _report_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, "\n".join(ctx.attr.root[NamesInfo].names.to_list()) + "\n")
    return [DefaultInfo(files = depset([out]))]

report = rule(
    implementation = _report_impl,
    attrs = {"root": attr.label(mandatory = True)},
)

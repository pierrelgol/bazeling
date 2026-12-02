# Picture 10,000 targets, each copying the names of ALL its ancestors into a
# fresh list: the memory bill grows quadratically and the build crawls. A depset
# avoids that. Each node stores only its own name (direct) plus POINTERS to the
# depsets of its deps (transitive), so shared parts exist once. :base is reached
# through both :a and :b, yet it appears a single time in the final set.
#
# _node_impl passes transitive = [], so every node forgets its deps and the
# report for :app only knows "app" (run it and look at the diff). Hand each
# node the depsets of its deps. (Each dep carries a NamesInfo: see 067.)

NamesInfo = provider(fields = {"names": "depset of target names, including all deps"})

def _node_impl(ctx):
    names = depset(
        direct = [ctx.label.name],
        transitive = [dep[NamesInfo].names for dep in ctx.attr.deps],
    )
    return [NamesInfo(names = names)]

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

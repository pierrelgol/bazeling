# Inside an aspect function there are two bags of attributes, and mixing
# them up is the classic first mistake:
#   ctx.attr       the aspect's OWN attributes (declared in aspect(attrs = ...))
#   ctx.rule.attr  the attributes of the TARGET being visited, as in BUILD
# Compare a doctor and a patient: the doctor's degree is not the patient's
# blood pressure.
#
# This aspect sums the weights of a tree of nodes. weight belongs to the node
# rule, and the aspect declares no attributes of its own, hence the error
# "No attribute 'weight' in attr". Read it from the right bag.

WeightInfo = provider(fields = {"total": "weight of this node and everything below it"})

def _weight_aspect_impl(target, ctx):
    total = ctx.rule.attr.weight
    for dep in ctx.rule.attr.deps:
        total += dep[WeightInfo].total
    return [WeightInfo(total = total)]

weight_aspect = aspect(
    implementation = _weight_aspect_impl,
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

def _scale_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, "total=%d\n" % ctx.attr.root[WeightInfo].total)
    return [DefaultInfo(files = depset([out]))]

scale = rule(
    implementation = _scale_impl,
    attrs = {"root": attr.label(mandatory = True, aspects = [weight_aspect])},
)

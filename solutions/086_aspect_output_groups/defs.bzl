# Aspects can create files too (ctx.actions works in them), but an aspect has
# no say over what a target builds by default: any DefaultInfo it returns is
# silently ignored. Surprising, and quiet about it! The channel for aspect
# files is OutputGroupInfo, a bag of named file sets, which the rule that
# applied the aspect reads back as target[OutputGroupInfo].group_name.
#
# name_aspect writes one file per node and merges the children's files, reading
# them from a group called "names". But it hands its own files out through
# DefaultInfo, so the group does not exist and the read blows up with
# "no field or method 'names'". Publish the files where the readers look.

def _name_aspect_impl(target, ctx):
    out = ctx.actions.declare_file(target.label.name + ".name")
    ctx.actions.write(out, target.label.name + "\n")
    files = depset(
        direct = [out],
        transitive = [dep[OutputGroupInfo].names for dep in ctx.rule.attr.deps],
    )
    return [OutputGroupInfo(names = files)]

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

def _bundle_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    files = ctx.attr.root[OutputGroupInfo].names
    arguments = ctx.actions.args()
    arguments.add_all(files)
    ctx.actions.run_shell(
        inputs = files,
        outputs = [out],
        arguments = [arguments],
        command = "cat \"$@\" | sort > " + out.path,
    )
    return [DefaultInfo(files = depset([out]))]

bundle = rule(
    implementation = _bundle_impl,
    attrs = {"root": attr.label(mandatory = True, aspects = [name_aspect])},
)

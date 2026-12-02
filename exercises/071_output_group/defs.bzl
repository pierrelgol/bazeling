# A rule can expose extra files besides its default outputs by returning an
# OutputGroupInfo. Each keyword is a group name holding a depset of files.
# Groups are not built by default, but you can ask for one by name, e.g.
# bazel build --output_groups=docs, or with filegroup(output_group = ...).

def _tool_impl(ctx):
    binary = ctx.actions.declare_file(ctx.label.name + ".bin")
    manual = ctx.actions.declare_file(ctx.label.name + ".md")
    ctx.actions.write(binary, "binary\n")
    ctx.actions.write(manual, "manual\n")
    return [
        DefaultInfo(files = depset([binary])),
        OutputGroupInfo(docs = depset([manual])),
    ]

tool = rule(implementation = _tool_impl)

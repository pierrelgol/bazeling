# attr.label_list() takes many labels. Inside the implementation,
# ctx.attr.srcs is a list of Targets: rich objects that carry the target's
# label and all of its providers. But actions want plain Files (things with a
# .path), and a Target is not one. Asking a Target for .path produces the
# gloriously confusing "Accessing providers via the field syntax on structs is
# deprecated and removed": Bazel thinks you were looking for a provider named
# "path".
#
# :both should concatenate a.txt and b.txt, but the implementation hands the
# Targets to the action. ctx has a sibling of ctx.attr that gives you the
# flattened Files for the same attribute. Use it.
def _concat_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    sources = ctx.files.srcs
    ctx.actions.run_shell(
        inputs = sources,
        outputs = [out],
        command = "cat %s > %s" % (" ".join([f.path for f in sources]), out.path),
    )
    return [DefaultInfo(files = depset([out]))]

concat = rule(
    implementation = _concat_impl,
    attrs = {"srcs": attr.label_list(allow_files = True)},
)

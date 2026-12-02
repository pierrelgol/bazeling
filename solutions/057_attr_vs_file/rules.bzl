# One label attribute, three ways to read it (here with allow_single_file = True):
#   ctx.attr.dep   the Target: has .label, its providers, and .files
#   ctx.file.dep   the single File it produces: has .path, .basename
#   ctx.files.dep  a list of all its Files
#
# Why bother with the Target at all? Because later chapters read providers
# (the facts a dependency publishes) from it, and only a Target has those. A File
# is just a path with good manners.
#
# :about reports the dependency's target name and its file name, and one of
# those two lines asks the wrong object: Bazel says "'File' value has no field
# or method 'label'". Ask the object that knows labels.
def _describe_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, "label: %s\nfile: %s\n" % (
        ctx.attr.dep.label.name,
        ctx.file.dep.basename,
    ))
    return [DefaultInfo(files = depset([out]))]

describe = rule(
    implementation = _describe_impl,
    attrs = {"dep": attr.label(allow_single_file = True)},
)

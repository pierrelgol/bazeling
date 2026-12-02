# Build settings are typed. config.bool() wants True or False, config.string()
# a string, config.int() a number, and the default you write in BUILD must be
# of that type; Bazel checks at load time. The default is the value every rule
# sees when nobody sets the flag.
#
# We want :verbose to be ON unless someone turns it off. In BUILD.bazel the
# default has the wrong type: Bazel says 'expected one of [False, True, 0, 1]
# ... but got "true" (string)'. Fix it there. (The report prints verbose=True
# with a capital T because Starlark's own true value is spelled that way.)

VerboseInfo = provider(fields = {"value": "True or False."})

def _verbose_impl(ctx):
    return [VerboseInfo(value = ctx.build_setting_value)]

verbose = rule(
    implementation = _verbose_impl,
    build_setting = config.bool(flag = True),
)

def _report_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, "verbose=%s\n" % ctx.attr.setting[VerboseInfo].value)
    return [DefaultInfo(files = depset([out]))]

report = rule(
    implementation = _report_impl,
    attrs = {"setting": attr.label(mandatory = True, providers = [VerboseInfo])},
)

FlavorInfo = provider(fields = {"value": "The current value of the flavor setting."})

def _flavor_impl(ctx):
    return [FlavorInfo(value = ctx.build_setting_value)]

flavor = rule(
    implementation = _flavor_impl,
    build_setting = config.string(flag = True),
)

def _scoop_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, ctx.attr.setting[FlavorInfo].value + "\n")
    return [DefaultInfo(files = depset([out]))]

scoop = rule(
    implementation = _scoop_impl,
    attrs = {"setting": attr.label(mandatory = True, providers = [FlavorInfo])},
)

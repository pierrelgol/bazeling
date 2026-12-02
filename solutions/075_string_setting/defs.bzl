# A user-defined build setting is a rule whose whole job is to carry one value.
# That value can be set on the command line (--//pkg:flavor=mint) or by a
# transition, and every rule that depends on the setting can read it. It is
# how you invent your own flags without touching Bazel.
#
# A rule becomes a build setting through the build_setting parameter of rule(),
# given a type constructor such as config.string() or config.int(); in the
# implementation the current value is then ctx.build_setting_value. Pass
# flag = True to the constructor if the command line should be allowed to set it.
#
# :flavor sets build_setting_default, but Bazel says the 'flavor' rule has no
# such attribute: only build-setting rules get one. Turn the rule into a setting.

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

# A transition changes the configuration (here: a build setting) along one
# dependency edge. The rest of the build keeps its settings, but whatever sits
# on the far end of the edge is built with the changed ones. Same target, two
# configurations: :plain_scoop can exist as "vanilla" and as "chocolate" in the
# same build, as two different configured targets.
#
# Attach a transition to an attribute through the attribute's cfg parameter.
# Two details to expect: the settings are named by FULL label inside the
# transition ("//pkg:flavor", never ":flavor"), and the attribute is still a
# list for label_list, so :dipped reads deps[0] as before.
#
# :dipped should see its dependency built with flavor = "chocolate". The
# transition below is written and ignored: the check still gets "vanilla".
# Hook it up.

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

def _chocolate_impl(settings, attr):
    return {"//exercises/080_transition_cfg:flavor": "chocolate"}

chocolate_transition = transition(
    implementation = _chocolate_impl,
    inputs = [],
    outputs = ["//exercises/080_transition_cfg:flavor"],
)

def _dipped_impl(ctx):
    return [DefaultInfo(files = ctx.attr.deps[0][DefaultInfo].files)]

dipped = rule(
    implementation = _dipped_impl,
    attrs = {"deps": attr.label_list(mandatory = True, cfg = chocolate_transition)},
)

# A transition must declare in advance what it touches:
#   inputs  = the settings its function may READ (the "settings" dict)
#   outputs = the settings its function may WRITE (the keys it returns)
# Bazel needs this to know, without running your code, which parts of the
# configuration the transition affects. Reading or returning an undeclared
# setting is an error. (A setting both read and written, like below, is
# listed in both.)
#
# This transition reads the current flavor and adds sprinkles on top. Its
# outputs list is empty, so Bazel rejects the key the function returns. List it.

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

def _sprinkles_impl(settings, attr):
    current = settings["//exercises/081_transition_outputs:flavor"]
    return {"//exercises/081_transition_outputs:flavor": current + "+sprinkles"}

sprinkles_transition = transition(
    implementation = _sprinkles_impl,
    inputs = ["//exercises/081_transition_outputs:flavor"],
    outputs = ["//exercises/081_transition_outputs:flavor"],
)

def _topped_impl(ctx):
    return [DefaultInfo(files = ctx.attr.deps[0][DefaultInfo].files)]

topped = rule(
    implementation = _topped_impl,
    attrs = {"deps": attr.label_list(mandatory = True, cfg = sprinkles_transition)},
)

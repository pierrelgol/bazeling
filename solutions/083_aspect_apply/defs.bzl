# An aspect is code that rides along with a target and bolts extra providers
# onto it, without that target's rule knowing. Picture a health inspector:
# the restaurants (rules) keep cooking, the inspector (aspect) clips a report
# to each. Here name_aspect clips a NamesInfo to every target it visits.
#
# A rule opts in per attribute: label attributes take an aspects list, and
# every target arriving through that attribute gets the aspects' providers.
# For example: attr.label(aspects = [lint_aspect]).
#
# :census reads NamesInfo from its deps, but never asked for the aspect, hence
# "doesn't contain declared provider 'NamesInfo'". Ask for it.

NamesInfo = provider(fields = {"names": "depset of target names"})

def _name_aspect_impl(target, ctx):
    return [NamesInfo(names = depset([target.label.name]))]

name_aspect = aspect(implementation = _name_aspect_impl)

def _plain_impl(ctx):
    return [DefaultInfo()]

plain = rule(implementation = _plain_impl)

def _census_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    names = depset(transitive = [dep[NamesInfo].names for dep in ctx.attr.deps]).to_list()
    ctx.actions.write(out, "\n".join(sorted(names)) + "\n")
    return [DefaultInfo(files = depset([out]))]

census = rule(
    implementation = _census_impl,
    attrs = {"deps": attr.label_list(aspects = [name_aspect])},
)

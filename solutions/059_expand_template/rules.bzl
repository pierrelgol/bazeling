# ctx.actions.expand_template(template, output, substitutions) copies a template
# file and replaces every occurrence of each key with its value. It is plain
# text replacement, no regex and no cleverness, which is exactly why real rules
# use it to stamp out launcher scripts, config files and headers without
# spawning a shell.
#
# "Plain" means the key must match the template's text character for
# character. A template written with @@CITY@@ needs the key "@@CITY@@", not
# "CITY". Compare template.txt with the keys below, and look at what the
# letter says when you run it: "Hello, {Ada}!". The replacement happened, just
# not where you meant.
def _fill_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.expand_template(
        template = ctx.file.template,
        output = out,
        substitutions = {
            "{NAME}": ctx.attr.who,
            "{TOOL}": "Bazel",
        },
    )
    return [DefaultInfo(files = depset([out]))]

fill = rule(
    implementation = _fill_impl,
    attrs = {
        "template": attr.label(allow_single_file = True),
        "who": attr.string(),
    },
)

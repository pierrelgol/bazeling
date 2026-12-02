# Legacy macros follow the naming convention (exercise 43) by habit. Symbolic
# macros enforce it: every target they declare must be called exactly "name",
# or "name" plus a separator ("_", "-" or ".") plus something.
#
# Notice that this BUILD file calls the macro only ONCE, so the collision from
# exercise 43 could never happen here. Bazel rejects the helper anyway: the rule
# is what lets it tell, for any target, which macro call made it, and what
# guarantees that two macro calls can never trample each other.
#
# Run it and read the error ("violates macro naming rules"), then fix the helper.
def _loud_impl(name, text, visibility):
    raw = name + "_raw"

    native.genrule(
        name = raw,
        outs = [raw + ".txt"],
        cmd = "echo '" + text + "' > $@",
    )

    native.genrule(
        name = name,
        srcs = [":" + raw],
        outs = [name + ".txt"],
        cmd = "tr a-z A-Z < $< > $@",
        visibility = visibility,
    )

loud = macro(
    implementation = _loud_impl,
    attrs = {"text": attr.string(mandatory = True)},
)

# Symbolic macros are declared with macro() instead of def. The difference is a
# typed interface: attrs lists every argument the macro takes, just like a
# rule's attrs, and Bazel checks each call against it. A typo or a wrong type
# fails at the call site with a precise message, instead of exploding deep
# inside your function. The implementation gets one parameter per attribute,
# plus "name" and "visibility", which every macro has for free.
#
# Example of an entry (not the one you need): "copies": attr.int(default = 1).
#
# The BUILD file passes text, but attrs is empty: "no such attribute 'text' in
# 'note' macro". Declare it, and make callers unable to forget it.
def _note_impl(name, text, visibility):
    native.genrule(
        name = name,
        outs = [name + ".txt"],
        cmd = "echo '" + text + "' > $@",
        visibility = visibility,
    )

note = macro(
    implementation = _note_impl,
    attrs = {
        "text": attr.string(mandatory = True),
    },
)

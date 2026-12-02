# Macros recap. report() takes a list of words and writes them, sorted, one
# per line, into <name>.txt. Everything is wired up except the implementation,
# which currently declares nothing (so Bazel says the check's input file is
# missing: a macro that does nothing succeeds beautifully).
#
# Declare the genrule yourself, using what you learned: native for rules, the
# main target is called name, the output is <name>.txt, and visibility is passed
# on. Starlark can sort the list (sorted()) and the shell can print one word
# per line (printf reuses its format for every extra argument).
#
# (configurable = False below because sorted() needs a real list, not a select().)
def _report_impl(name, words, visibility):
    native.genrule(
        name = name,
        outs = [name + ".txt"],
        cmd = "printf '%s\\n' " + " ".join(sorted(words)) + " > $@",
        visibility = visibility,
    )

report = macro(
    implementation = _report_impl,
    attrs = {"words": attr.string_list(mandatory = True, configurable = False)},
)

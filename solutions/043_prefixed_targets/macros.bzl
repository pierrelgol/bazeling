# Every target a macro creates lands in the caller's package, and a package
# is one big namespace. A helper hard-coded as "raw" is created once per call,
# so the second call dies with "genrule rule 'raw' conflicts with existing
# genrule rule". Two roommates, both labelling their milk "mine".
#
# Convention: the main target is called "name"; helpers are "name_something",
# so they are unique whenever the callers' names are. Make loud() follow it.
def loud(name, text):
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
    )

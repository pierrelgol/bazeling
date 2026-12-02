# Callers expect a macro to behave like a normal rule: they pass visibility,
# tags = ["manual"], testonly, and it should simply work. A macro with a fixed
# signature does not: Bazel stops with "got unexpected keyword argument:
# visibility", and you would have to add a parameter for every attribute
# anyone might ever want. (Whack-a-mole, but with pull requests.)
#
# Starlark has the cure: a function can collect all the keyword arguments it
# did not name into one dict, and a call can spread a dict back out into
# keyword arguments. Both are spelled with a double star.
#
# :note must be visible to ./consumer. Let note() pass the extras on to the
# genrule it declares: the main target, the one callers think of as "the"
# target.
def note(name, text, **kwargs):
    native.genrule(
        name = name,
        outs = [name + ".txt"],
        cmd = "echo '" + text + "' > $@",
        **kwargs
    )

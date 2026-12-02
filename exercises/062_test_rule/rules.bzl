# A test is just a program whose exit code is the verdict: 0 passes, anything
# else fails. What makes it a TEST (something "bazel test" will pick up, retry,
# time out and report on) is the rule declaration, not the script. Bazel even
# polices the naming: rules that are tests must have names ending in _test,
# and rules that are not must not. Names are promises; Bazel checks them.
#
# equal_test has the promising name and a script that compares two strings,
# but rule() declares a plain executable. Loading the package therefore stops
# with: "Invalid rule class name 'equal_test', test rule class names must end
# with '_test' and other rule classes must not". Make the declaration match the
# name. (:strings_match_test in BUILD.bazel is the real check: it must pass.)

def _equal_test_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(
        script,
        "#!/bin/sh\n[ '%s' = '%s' ]\n" % (ctx.attr.actual, ctx.attr.expected),
        is_executable = True,
    )
    return [DefaultInfo(executable = script)]

equal_test = rule(
    implementation = _equal_test_impl,
    attrs = {
        "actual": attr.string(),
        "expected": attr.string(),
    },
    executable = True,
)

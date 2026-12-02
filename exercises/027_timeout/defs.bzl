"""A test that checks how much time Bazel gives it. Not part of the exercise."""

def _budget_test_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(script, """#!/bin/sh
echo "Bazel gave this test $TEST_TIMEOUT seconds"
[ "$TEST_TIMEOUT" -ge 300 ] || { echo "not enough: the job needs at least 300"; exit 1; }
""", is_executable = True)
    return [DefaultInfo(executable = script)]

budget_test = rule(
    implementation = _budget_test_impl,
    test = True,
)

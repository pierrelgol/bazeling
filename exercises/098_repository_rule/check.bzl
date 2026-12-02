"""Tiny check rule for this nested workspace (it cannot load the root's //internal:check.bzl). Do not edit."""

def _file_content_test_impl(ctx):
    expected = ctx.actions.declare_file(ctx.label.name + ".expected")
    ctx.actions.write(expected, ctx.attr.expected)
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(script, "#!/bin/sh\ndiff -u '%s' '%s' || { echo 'Content differs (lines marked + are what you produced).'; exit 1; }\n" % (expected.short_path, ctx.file.src.short_path), is_executable = True)
    return [DefaultInfo(executable = script, runfiles = ctx.runfiles(files = [expected, ctx.file.src]))]

file_content_test = rule(
    implementation = _file_content_test_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
        "expected": attr.string(mandatory = True),
    },
    test = True,
)

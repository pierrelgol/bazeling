"""Test rules the exercises use to check their results. Learners never need to edit this file."""

def _write_test_script(ctx, lines):
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(script, "#!/bin/sh\n" + "\n".join(lines) + "\n", is_executable = True)
    return script

def _file_content_test_impl(ctx):
    expected = ctx.actions.declare_file(ctx.label.name + ".expected")
    ctx.actions.write(expected, ctx.attr.expected)
    script = _write_test_script(ctx, [
        "diff -u '%s' '%s' && exit 0" % (expected.short_path, ctx.file.src.short_path),
        "echo 'The content of %s is not what the check expected. Lines starting with - are missing from your output; lines starting with + should not be there.'" % ctx.file.src.short_path,
        "exit 1",
    ])
    return [DefaultInfo(executable = script, runfiles = ctx.runfiles(files = [expected, ctx.file.src]))]

_file_content_test = rule(
    implementation = _file_content_test_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
        "expected": attr.string(mandatory = True),
    },
    test = True,
)

def _file_contains_test_impl(ctx):
    lines = []
    for substring in ctx.attr.substrings:
        lines.append("grep -qF -- %s '%s' || { echo %s; exit 1; }" % (
            shell_quote(substring),
            ctx.file.src.short_path,
            shell_quote("%s does not contain: %s" % (ctx.file.src.short_path, substring)),
        ))
    script = _write_test_script(ctx, lines)
    return [DefaultInfo(executable = script, runfiles = ctx.runfiles(files = [ctx.file.src]))]

_file_contains_test = rule(
    implementation = _file_contains_test_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
        "substrings": attr.string_list(mandatory = True),
    },
    test = True,
)

def _run_test_impl(ctx):
    expected = ctx.actions.declare_file(ctx.label.name + ".expected")
    ctx.actions.write(expected, ctx.attr.expected_output)
    command = " ".join([ctx.executable.bin.short_path] + [shell_quote(arg) for arg in ctx.attr.args_to_pass])
    script = _write_test_script(ctx, [
        "actual=$(%s 2>&1)" % command,
        "code=$?",
        "if [ \"$code\" -ne %d ]; then echo \"Expected exit code %d but got $code. Output was:\"; echo \"$actual\"; exit 1; fi" % (ctx.attr.expected_code, ctx.attr.expected_code),
        "printf '%%s\\n' \"$actual\" | diff -u '%s' - && exit 0" % expected.short_path,
        "echo 'The program printed something other than what the check expected. Lines starting with - are missing from its output; lines starting with + should not be there.'",
        "exit 1",
    ])
    runfiles = ctx.runfiles(files = [expected]).merge(ctx.attr.bin[DefaultInfo].default_runfiles)
    return [DefaultInfo(executable = script, runfiles = runfiles)]

_run_test = rule(
    implementation = _run_test_impl,
    attrs = {
        "bin": attr.label(executable = True, cfg = "target", mandatory = True),
        "args_to_pass": attr.string_list(),
        "expected_output": attr.string(mandatory = True),
        "expected_code": attr.int(default = 0),
    },
    test = True,
)

def shell_quote(text):
    return "'" + text.replace("'", "'\\''") + "'"

def file_content_test(name, size = "small", **kwargs):
    # Checks finish in milliseconds; the default "medium" size makes Bazel nag about it.
    _file_content_test(name = name, size = size, **kwargs)

def file_contains_test(name, size = "small", **kwargs):
    # Checks finish in milliseconds; the default "medium" size makes Bazel nag about it.
    _file_contains_test(name = name, size = size, **kwargs)

def run_test(name, size = "small", **kwargs):
    # Checks finish in milliseconds; the default "medium" size makes Bazel nag about it.
    _run_test(name = name, size = size, **kwargs)

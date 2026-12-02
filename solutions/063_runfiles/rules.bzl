# Bazel is picky about what a running program can see. When "bazel run" or a
# test launches your binary, it gets a runfiles tree: the binary itself plus
# exactly the files its rule shipped along. Everything else is invisible, even
# if it sits right next to the BUILD file. This is the feature, not a bug: it
# is why a binary that works on your laptop (where the whole repo is lying
# around) does not mysteriously break in CI (where it is not).
#
# Runfiles are not inputs of the action that wrote the script; they are what
# the finished binary will need later. ctx.runfiles(...) builds such a bundle,
# and DefaultInfo has a slot for it. (short_path below is the file's path as
# seen from inside the runfiles tree, which is why the script can cat it.)
#
# The script cats data.txt but never ships it, so you see "No such file or
# directory" at run time. Ship the file.

def _reader_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(script, "#!/bin/sh\ncat %s\n" % ctx.file.data.short_path, is_executable = True)
    return [DefaultInfo(
        executable = script,
        runfiles = ctx.runfiles(files = [ctx.file.data]),
    )]

reader = rule(
    implementation = _reader_impl,
    executable = True,
    attrs = {"data": attr.label(allow_single_file = True)},
)

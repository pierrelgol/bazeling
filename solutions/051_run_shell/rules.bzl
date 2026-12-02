# ctx.actions.run_shell runs a shell command to turn input files into output
# files. The catch: Bazel runs each action in a sandbox containing ONLY the
# files the action declares as inputs. That is not Bazel being fussy. If an
# action could read files it never mentioned, Bazel could not know to rerun it
# when they change, and the cache would happily serve you stale results.
#
# :loud should upper-case input.txt, but run_shell is never told about that
# file. Run it and the sandbox answers: "No such file or directory", for a
# file that is sitting right there in your checkout. Declare it as an input.
def _shout_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.run_shell(
        inputs = [ctx.file.src],
        outputs = [out],
        command = "tr a-z A-Z < %s > %s" % (ctx.file.src.path, out.path),
    )
    return [DefaultInfo(files = depset([out]))]

shout = rule(
    implementation = _shout_impl,
    attrs = {"src": attr.label(allow_single_file = True)},
)

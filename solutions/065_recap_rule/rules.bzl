# Rules recap: write a whole rule body yourself, no safety net.
#
# bundle takes a banner (a string) and some source files, and must produce
# <name>.txt: the banner on the first line, then the sources pasted below it,
# like a release-notes file that opens with a headline. The attributes are
# done. The implementation (where the "not implemented" error comes from) needs:
#   1. an output file declared for this target
#   2. one action that creates it (run_shell plus ctx.actions.args works well:
#      mind which verb takes a single value and which takes a list)
#   3. a DefaultInfo that reports the file, so "bazel build" knows what it made

def _bundle_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    args = ctx.actions.args()
    args.add(out)
    args.add(ctx.attr.banner)
    args.add_all(ctx.files.srcs)
    ctx.actions.run_shell(
        inputs = ctx.files.srcs,
        outputs = [out],
        arguments = [args],
        command = 'out="$1"; banner="$2"; shift 2; { echo "$banner"; cat "$@"; } > "$out"',
    )
    return [DefaultInfo(files = depset([out]))]

bundle = rule(
    implementation = _bundle_impl,
    attrs = {
        "banner": attr.string(mandatory = True),
        "srcs": attr.label_list(allow_files = True),
    },
)

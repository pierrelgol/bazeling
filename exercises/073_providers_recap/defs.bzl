# Recap: providers and depsets, all in one go.
#
# Every :tagged target carries a TagInfo, a depset of tags (its own plus those
# of its deps). :tag_report must collect the tags of its root and write them to
# its output file, one per line, in alphabetical order. Why sort? Because a
# depset's default order is unspecified, and tests that depend on luck are the
# kind that fail on Friday evenings.
#
# _report_impl is empty, and Bazel complains: "The following files have no
# generating action". It declared tags.txt but nobody writes it. Fill the
# function: read the provider, flatten once, sort, write, and report the file.

TagInfo = provider(fields = {"tags": "depset of strings"})

def _tagged_impl(ctx):
    tags = depset(
        direct = [ctx.attr.tag],
        transitive = [dep[TagInfo].tags for dep in ctx.attr.deps],
    )
    return [TagInfo(tags = tags)]

tagged = rule(
    implementation = _tagged_impl,
    attrs = {
        "tag": attr.string(mandatory = True),
        "deps": attr.label_list(providers = [TagInfo]),
    },
)

def _report_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    # Write your code here.
    return [DefaultInfo()]

tag_report = rule(
    implementation = _report_impl,
    attrs = {"root": attr.label(mandatory = True, providers = [TagInfo])},
)

def _picked_repo_impl(repository_ctx):
    repository_ctx.file("BUILD.bazel", 'exports_files(["fruit.txt"])\n')
    repository_ctx.file("fruit.txt", repository_ctx.attr.color + " apple\n")

_picked_repo = repository_rule(
    implementation = _picked_repo_impl,
    attrs = {"color": attr.string(mandatory = True)},
)

def _fruits_impl(module_ctx):
    color = module_ctx.modules[0].tags.pick[0].color
    _picked_repo(name = "picked", color = color)

fruits = module_extension(
    implementation = _fruits_impl,
    tag_classes = {"pick": tag_class(attrs = {"color": attr.string(mandatory = True)})},
)

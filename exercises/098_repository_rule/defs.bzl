def _generated_repo_impl(repository_ctx):
    repository_ctx.file("BUILD.bazel", 'exports_files(["message.txt"])\n')
    repository_ctx.file("message.txt", repository_ctx.attr.message + "\n")

generated_repo = repository_rule(
    implementation = _generated_repo_impl,
    attrs = {"message": attr.string(mandatory = True)},
)

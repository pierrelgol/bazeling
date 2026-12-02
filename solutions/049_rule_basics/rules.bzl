# Writing rules. A rule is a recipe Bazel runs once per target in a BUILD file.
# Its implementation function receives a ctx, declares files, attaches actions
# that create them, and returns "providers": small bundles of facts for
# whoever depends on this target.
#
# The most basic provider is DefaultInfo. Its `files` argument is a depset
# (Bazel's set type; a later chapter explains why it exists) of the files the
# target produces: "when somebody asks for me, hand them these". Return an
# empty list instead and your target is a very polite no-op. It builds fine,
# produces nothing, and the check complains that ':hello' "must produce a
# single file".
#
# The action below is fine; the implementation just forgets to announce its
# output. Return the DefaultInfo, wrapping the file in a depset.
def _greeting_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    ctx.actions.write(out, "hello from a rule\n")
    return [DefaultInfo(files = depset([out]))]

greeting = rule(implementation = _greeting_impl)

# attr.label_list(providers = [LibInfo]) is a bouncer at the door of an
# attribute: every target listed there must return a LibInfo, or Bazel turns it
# away at analysis time with a clear message. Without the bouncer, the same
# mistake surfaces later as a crash deep inside your implementation, naming
# nobody in particular.
#
# Here the bouncer is on duty, and it rejects :core, which is a perfectly
# innocent lib: "does not have mandatory providers: 'LibInfo'". The envelope
# is built in _lib_impl, but... where does it go? Read the function slowly.

LibInfo = provider(fields = {"name": "name of the library"})

def _lib_impl(ctx):
    info = LibInfo(name = ctx.label.name)
    return [DefaultInfo()]

lib = rule(implementation = _lib_impl)

def _app_impl(ctx):
    out = ctx.actions.declare_file(ctx.label.name + ".txt")
    names = [dep[LibInfo].name for dep in ctx.attr.libs]
    ctx.actions.write(out, "\n".join(names) + "\n")
    return [DefaultInfo(files = depset([out]))]

app = rule(
    implementation = _app_impl,
    attrs = {"libs": attr.label_list(providers = [LibInfo])},
)

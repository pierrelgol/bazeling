# "Runnable" is a promise with two halves. The rule declares itself executable
# in its rule(...) call, and every target it creates must then name the one
# file Bazel should launch. Think of a food truck: the sign says "we serve
# food" (half one), but you still have to point at the grill (half two).
#
# Do not confuse the two lists in DefaultInfo: "files" is what the target
# produces (what bazel build prints), while the executable is the one file that
# bazel run starts. A target can produce ten files and run exactly one.
#
# hello_bin writes a fine little script but only reports it as a plain output.
# Bazel notices and refuses: "The rule 'hello_bin' is executable. It needs to
# create an executable File and pass it as the 'executable' parameter to the
# DefaultInfo it returns." Do what it says.

def _hello_bin_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name + ".sh")
    ctx.actions.write(script, "#!/bin/sh\necho hello from my own binary\n", is_executable = True)
    return [DefaultInfo(files = depset([script]))]

hello_bin = rule(
    implementation = _hello_bin_impl,
    executable = True,
)

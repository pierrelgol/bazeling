load("//internal:check.bzl", "file_content_test")

# A macro may declare any mix of rules, tests included. That is its real
# selling point: ship a target together with its own test, and nobody can
# forget to write the test (they cannot even forget to run it).
#
# message() should declare, next to the file, a test called <name>_test that
# checks the file holds the text plus a newline. file_content_test (loaded
# above) takes a src and the expected content.
#
# Right now no such test exists, and Bazel's complaint is oddly worded:
# "expecting a test or a test_suite rule but ':hello_test' is not one". It
# means the target is simply missing. Add it to the macro.
def message(name, text):
    native.genrule(
        name = name,
        outs = [name + ".txt"],
        cmd = "echo '" + text + "' > $@",
    )

    file_content_test(
        name = name + "_test",
        src = ":" + name,
        expected = text + "\n",
    )

# Functions are defined with def and live in .bzl files: BUILD files may not
# contain def (but they may call functions loaded from .bzl files).
#
# Unlike Ruby or Rust, Starlark never returns "the last expression" for you.
# A function with no return statement quietly gives back None, and None only
# complains later, far from where it was born, like a lost glove. The BUILD
# file's error mentions "NoneType": that is the glove.
def exclaim(text):
    text = text.upper() + "!"
    # (something is missing here)

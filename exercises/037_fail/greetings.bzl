GREETINGS = {
    "en": "Hello",
    "fr": "Bonjour",
}

def greeting(language):
    if language not in GREETINGS:
        fail("unknown language '%s', known ones: %s" % (language, ", ".join(GREETINGS.keys())))
    return GREETINGS[language]

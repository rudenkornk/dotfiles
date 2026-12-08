BEGIN {
    for (i = 1; i <= length(russian); i++)
        keys[substr(russian, i, 1)] = substr(english, i, 1)

    for (i = 1; i < ARGC; i++) {
        arg = ARGV[i]
        translated[i] = ""
        for (j = 1; j <= length(arg); j++) {
            char = substr(arg, j, 1)
            if (char in keys) {
                char = keys[char]
                changed = 1
            } else if (char ~ /[[:alpha:]]/ && char !~ /[Ѐ-ӿԀ-ԯᲀ-᲏Ꙁ-ꚟ]/) {
                exit
            }
            translated[i] = translated[i] char
        }
    }
    if (changed)
        for (i = 1; i < ARGC; i++)
            printf "%s%c", translated[i], 0
    exit
}

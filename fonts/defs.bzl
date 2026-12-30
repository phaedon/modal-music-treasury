"""A rule that gives LilyPond the fonts it needs."""

load("@rules_lilypond//lilypond/private:provider.bzl", "LilyPondProvider")

def _lilypond_fonts_impl(ctx):
    files = depset(ctx.files.srcs)
    return [
        DefaultInfo(files = files),
        LilyPondProvider(
            music_var = "",
            quotes = {},
            quote_transpositions = {},
            transposition = "",
            includes = files,
        ),
    ]

lilypond_fonts = rule(
    doc = "Fonts for the deps of a lilypond_library, whose own srcs can only be .ly and .ily files.",
    implementation = _lilypond_fonts_impl,
    attrs = {
        "srcs": attr.label_list(allow_files = [".otf", ".ttf"]),
    },
)

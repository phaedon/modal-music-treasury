\version "2.26.0"

% Loads the font. Scores get it from lib/makam-includes.ily.
\include "lib/fonts.ily"

\header {
  title = \markup \override #'(font-name . "Dragomuse Rika Bold") \fontsize #4
    "كمانى متوفى تتيوس افندينك قارجغار ساز سماعيسى"
  composer = \markup \override #'(font-name . "Dragomuse Rika") "حاجى عارف بك"
}

\score {
  <<
    \new Voice = "m" \relative c'' { a4 b c d | c b a2 }
    \new Lyrics \with { \override LyricText.font-name = "Dragomuse Rika" }
      \lyricsto "m" { بر غن جه يه بر خا ره }
  >>
}

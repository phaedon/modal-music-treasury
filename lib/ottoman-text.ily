%% Lyrics and verses in the Ottoman alphabet, together with the same words in Latin letters.

\version "2.26.0"

% For the line of syllables under the notes: \new Lyrics \with \OttomanLyrics \lyricsto ...
% The syllables run from left to right with the notes.
OttomanLyrics = \with {
  \override LyricText.font-name = "Dragomuse Rika"
  \override LyricText.font-size = #2
  % A fixed height, so that tall letters and vowel signs don't move the line down.
  \override LyricText.Y-extent = #'(-0.8 . 3.4)
  \override LyricText.vertical-skylines = #'()
}

% One line of a poem: Latin letters on the left, and Ottoman on the right.
#(define-markup-command (OttomanVerse layout props latin ottoman) (markup? markup?)
   (interpret-markup layout props
     #{
       \markup \fill-line {
         #latin
         \override #'(font-name . "Dragomuse Rika") \fontsize #3 #ottoman
       }
     #}))

% The poem under the music. Its lines are further apart than those of a poem in Latin letters
% only, because rik'a has tall letters.
#(define-markup-command (OttomanVerses layout props verses) (markup-list?)
   (interpret-markup layout props
     #{ \markup \override #'(baseline-skip . 6) \column #verses #}))

\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%

teslim = \relative c' {
  d'4 c8 d c4 bfk
  bfk8 a a g f4 bfk4~ bfk8 a16 bfk c8 bfk a4 g8 a g8. f16 e8 f e4 g8 e f4.
}

haneOne = \relative c' {
  \Hane "I." ""
  f'4. e8 f4 g8 a g8. f16 e8 f e4 d4~ d e8 f e4 d4
  e8 d c8 bfc c2 d8 e d c d4 a'16 g a8 g8 f e8 f e4 g16 f g8 f2 c4 f4
  f8 g f e e f e d e d c bfc c4 d4~ \teslim g8 f4 g |
}

haneTwo = \relative c' {
  \Hane "II." ""
  g''8. f16 e8 f e4 f g2 g8 afb g f g afb16 bfc afb8 g g f f e
  f4. afb8 g4 afb afb8 bfc afb g g afb g f f g f e e f e dfb dfb16 c dfb e dfb8 c c2
  r4 bfc8 c dfb e dfb c c dfb c bfc c4 d4~ \teslim a'8 g4 a |
}

haneThree = \relative c' {
  \Hane "III." ""
  g''4 a a g8 bfk a g f e f8. e16 d8 cb d4 c'8 bfc d4 c8 bfc
  c8. bfc16 a4~ a a8 a a bfk a g g8. f16 e8 f e d d cb d2 r4 d8 d d e d cb
  cb d cb bfb bfb16 a bfb cb bfb8 a a4. c8 bfc4 c \teslim bfk'8 a4 bfk |
}

haneFour = \relative c' {
  \Hane "IV." ""
  a''4 bfk bfk8 c bfk a bfk8. a16 g8 a g4 f4~ f g8 a g4 f
  g8 a g a a2 f8 g a bfk a4 g8 a g f f e e d d cb d2. f4
  f8 g f e e f e d e d c bfc c4 d4~ \teslim c,8 d e f4-\MyRehearse #'(-2.0 . -2.0) "(Fine)" |
}

barlinesForm = {
  \repeat unfold 4 { s1*14 }
}

breaksForm = {
  \autoLineBreaksOff
  \repeat unfold 2 { s1*3 \break s1*4 \break s1*3 \break s1*4 \break }
  s1*3 \break s1*4 \break s1*3 \break s1*4 \pageBreak
  s1*3 \break s1*4 \break s1*3 \break s1*4
}

melodyForm = {
  \usul \DevriKebir 14/1
  \key f \acemasiran
  \haneOne \bar "||"
  \haneTwo \bar "||"
  \haneThree \bar "||"
  \haneFour \bar "|."
}

% The usul, once under the first cycle.
% Cantemir's pattern, in notes eight times as long.
usulCantemir = { \shiftDurations #-3 #0 \DevriKebirCantemir }

%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\AcemAsiranText \PesrevText}
  titleLC = \markup {\AcemAsiranTextLC \PesrevTextLC}
  formUC = \PesrevText
  formLC = \PesrevTextLC
  subtitleText = \markup {""}
  composername = \NeyzenDedeSalihEfendi
  composerdate = \NeyzenDedeSalihEfendiDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \MuzaafDevriKebirText}
  tempopiece = \markup {""}
  musicsource = \markup {""}
  scribe = "Adam Good"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {""}
}

\paper {
  ragged-last-bottom = ##t
  system-system-spacing.basic-distance = #12
}

\book {
  \score {
    <<
      \new Staff <<
        \new Voice = "barlinesForm" \barlinesForm
        \new Voice = "breaksForm" \breaksForm
        \new Voice = "melodyForm" <<
          \StaffOverrides
          \melodyForm
        >>
      >>
      \new DrumStaff { \kudumStaff \submeasureBarsOn \usulCantemir }
      \new DrumStaff { \kudumStaff \submeasureBarsOn \MuzaafDevriKebirVelveleTwo }
    >>
    \layout {
      \context { \Score \override SpacingSpanner.base-shortest-duration = #(ly:make-moment 1/16) }
    }
  }
}

%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%

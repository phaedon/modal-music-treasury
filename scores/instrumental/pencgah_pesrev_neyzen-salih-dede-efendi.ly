\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%

HaneOne = \relative c' {
  \Hane "I." ""
  b'8 cb b4 cb8 d cb d cb4 d8 d d4 e8 f e8. d16 cb8 d cb4 d4 d b8 cb
  d4 e d8 e d e d4 c8 bfc c d c bfc a4 bfc g4. e'8 d e d cb |
  b2 cb8 d cb4 d8 e d4 e2 fb8. e16 fb8 g fb8. e16 d8 cb d4 e8 f
  e fb d4 e16 fb g8 fb e e8. d16 cb8 d cb4 e16 d e8 d4. bfc8 c bfc d d g,4. r8 |
}

Teslim = \relative c' {
  \CustomSegno "Teslim" ""
  \repeat volta 4 {
    d'2 f8. e16 d8 c bfc4. e8 d4 c8 bfc a2 bfc8. a16 bfc8 c d c bfc a
    g4. c8 bfc a bfc4 a8 bfc c d c bfc c4 b8 cb d e cb4 d4 r e16 d e8 |
    d4. g8 fb4 g r8 d4 g8 f e d c bfc4 e e8 f e d d e d c
    c d c bfc bfc8. a16 g4 a16 bfc c8 bfc a a8. g16 fb8 g fb4 a16 g a8
  }
  \alternative {
    { \VoltaText "II." "Hâne'ye" g4. d'8 cb4 d | \bar "|." }
    { \VoltaText "III." "Hâne'ye" g,4. g'8 fb4 g | \bar "|." }
    { \VoltaText "IV." "Hâne'ye" g,4. g'8 fb4 g | \bar "|." }
    { \VoltaText "Karar" "" g,2~ g4 r-\MyRehearse #'(-2.0 . -2.0) "(Fine)" | \bar "|." }
  }
}

HaneTwo = \relative c' {
  \Hane "II." ""
  cb'4 d8 d d4 cb d8 e d cb d4 e d16 cb d e d8 cb bfb8. a16 g4
  b8 cb b4 cb8 d cb4 d4. e8 d cb b4 b a b cb d4. e8 fb4 r |
  fb8. e16 fb8 g fb4 g8 a fb g e fb d4 r e8. d16 e8 fb g4 a
  g16 fb g a g8 fb e fb d4 e16 fb g8 fb e e8. d16 cb8 d cb4 e16 d e8 d4. bfc8 c bfc d d g,4. r8-\MySegno #'(-0.0 . -0.0) |
}

HaneThree = \relative c' {
  \Hane "III." ""
  fb'4 g4 g a8 bfk a g g fb g2 d8 e fb g e4 d d8 c c bfc bfc8. a16 g4
  r a'8 a a bfk a g a16 bfc c8 bfc a a8. g16 fb8 g fb4 a16 g a8 g2 |
  g8 fb g4 d g fb8 g fb e d4 a' a8 bfk a g g a g f f g f e f8. e16 d4
  e8 f e f e8. d16 cb8 d cb4 e16 d e8 d4. bfc8 c bfc d d g,4. r8-\MySegno #'(-0.0 . -0.0) |
}

HaneFour = \relative c' {
  \Hane "IV." ""
  fb'4 g4~ g a8 bfk a g fb e d2 e8 fb d e fb g e fb g a fb g a4. bfc8
  a bfc g4 r c c8. bfc16 a8 bfk a g fb g fb4 a16 g a8 g2 |
  r4 c c bfc c8 d c d bfc c a4 bfc8 c bfc c a bfc g4 a8 bfk a bfk a g fb4
  g4. c8 bfc c a4 g16 fb g a g8 fb e fb d4 d16 c d e d8 c bfc8. a16 g4-\MyRehearse #'(-7.0 . -2.0) "D.S. al fine" |
}

% One cycle over 14 half notes: 3+2+2+3+2+2. Each section is two cycles.
% Every dotted barline starts a new measure number, and accidentals start over there.
%CycleBars = \dottedBars 2 3,2,2,3,2,2

barlinesForm = {
  %  % I. Hâne, Teslim with its first ending
  %  \repeat unfold 4 \CycleBars
  %  % The other three endings
  %  \repeat unfold 3 { \forgetAccidentals s1 }
  %  % II., III. and IV. Hâne
  %  \repeat unfold 6 \CycleBars
}

% Each cycle takes two lines, 3+2+2 half notes each.
%CycleLines = { s2*7 \break s2*7 \break }

breaksForm = {
  %   \autoLineBreaksOff
  %   \repeat unfold 3 \CycleLines
  %   % The four endings are on a line of their own.
  %   s2*7 \break s2*5 \break s1*4 \break
  %   \repeat unfold 6 \CycleLines
}

%DevriKebir = #'((1 1 1) (1 1) (1 1) (1 1 1) (1 1) (1 1))

melodyForm = {
  %\DevriKebirFourteenTwo
  \usul \DevriKebir 14/2
  \key g \pencgah
  \HaneOne \bar "||" \break
  \Teslim \pageBreak
  \HaneTwo \bar "||" \break
  \HaneThree \bar "||" \break
  \HaneFour \bar "||"
}

lyricsOne = \new Lyrics \lyricsto "melodyForm" { _ }
lyricsTwo = \new Lyrics \lyricsto "melodyForm" { _ }
lyricsThree = \new Lyrics \lyricsto "melodyForm" { _ }
lyricsPrint = \markup { }

UsulFormPatternOne = {
  \shiftDurations #-2 #0
  \repeat unfold 1 { \DevriKebirCantemir }
}

UsulFormPatternTwo = {
  \repeat unfold 1 { \DevriKebirCantemir }
}

UsulFormPatternThree = {
  \repeat unfold 1 { \DevriKebirCantemir }
}


%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\PencgahText \PesrevText}
  titleLC = \markup {\PencgahTextLC \PesrevTextLC}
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
  ragged-last-bottom = ##t %t is default
  %system-system-spacing.basic-distance = #12
}

\book {
  \score {
    <<
      \new Staff <<
        \new Voice = "barlinesForm" << \barlinesForm >>
        \new Voice = "breaksForm" << \breaksForm >>
        \new Voice = "melodyForm" \transpose g g <<
          \StaffOverrides \melodyForm
        >>
        \new Lyrics \lyricsto "melodyForm" \lyricsOne \lyricsTwo \lyricsThree
      >>
      \new DrumStaff { \kudumStaff \submeasureBarsOn \UsulFormPatternOne }
      %\new DrumStaff { \kudumStaff \submeasureBarsOn \UsulFormPatternTwo }
      %\new DrumStaff { \kudumStaff \submeasureBarsOn UsulFormPatternThree }
    >>
    \layout {
      %\MyLayout
      \context { \Score \override SpacingSpanner.base-shortest-duration = #(ly:make-moment 1 32) }
      %\context { \Score \remove "Bar_number_engraver" }
    }
  }
  %{ \lyricsPrint %}
}

%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%

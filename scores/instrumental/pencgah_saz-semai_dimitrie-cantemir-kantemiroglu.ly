\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%

LickOne = \relative c' {
  e'4 d16 d d4 c8 bfc e d c |
  bfc4 a16 a a8 bfc g4 e'8 d c |
  bfc4 g8 a8. g16 a8 bfc g4
}

HaneOne = \relative c' {
  \Hane "I." ""
  \LickOne e'8 |
  d16 cb b8 cb d4 cb8 d e16 f e d cb8 |
  d4 e8 d cb b cb d4 r8 |
  \LickOne
  r8-\MyRehearse #'(-2.0 . -2.0) "(Fine)" |
}

HaneTwo = \relative c' {
  \Hane "II." ""
  d'16 cb b8 cb d4 cb8 d e16 f e8 d |
  d4 f8 e d cb b a4 g8 |
  d'16 cb b8 cb d4 cb8 d e16 f e d cb8 |
  d4 d16 d d8 e d cb b4 r8 |
  d16 cb b8 cb d4 cb8 d e16 f e d cb8 |
  d4 d16 d d4 e16 fb g a g4 r8 |
  d4 d16 d d4 e8 fb g4 r8 |
  g4 e8 fb4 fb8 d e4 fb8 |
  d4 d16 d d4 a'8 fb g4 a8 |
  g4 e8 fb4 fb8 d e4 fb8 |
  d4 d16 d d4 e8 fb g fb a |
  g f e d e d c bfc4 r8 |
  bfc4 a8 bfc4 c d e8 |
  d4 c8 d4 c8 bfc a g e' |
  d16 cb b8 cb d4 cb8 d e16 f e d cb8 |
  d4 d16 d d8. g16 fb8 g a4 r8 |
}

HaneThree = \relative c' {
  \Hane "III." \CurcunaText
  a''8 a16 g8 a g8. | f16 e d cb8 d e8. |
  fb16 g a bfc8 c bfc8. | a16 bfc a bfc8 g a8. |
  a8 a16 g8 a g8. | f8 f16 e8 d16 cb d8. |
  e16 f g e8 f e8. | d16 e d e8 cb d8. |
}

HaneFour = \relative c' {
  \Hane "IV." \YurukSemaiText
  \repeat volta 2 {
    d'8 cb bfb cb bfb a |
    bfb a g fb g4 |
    d'8 cb bfb cb bfb a |
    bfb a cb a bfb4 |
    d8 cb bfb cb a f' |
    e d cb bfb a g |
    fb g a g a bfb |
    g a16 g a8 fb g4-\MyRehearse #'(-6.0 . -2.0) "D.C. al fine" |
  }
}

barlinesForm = { }

breaksForm = { }

melodyForm = {
  \usul \AksakSemai 10/8
  \key g \pencgah
  \HaneOne \bar "|." \break
  \HaneTwo \bar "||" \break
  \usul \Curcuna 10/16
  \newSpacingSection
  \HaneThree \bar ".|:-||" \break
  \usul \YurukSemai 6/8
  \newSpacingSection
  \HaneFour
}

lyricsOne = \new Lyrics \lyricsto "melodyForm" { _ }
lyricsTwo = \new Lyrics \lyricsto "melodyForm" { _ }
lyricsThree = \new Lyrics \lyricsto "melodyForm" { _ }
lyricsPrint = \markup { }

% A pattern fits the last \usul above it in the file, so each names its own.
UsulFormPatternOne = {
  \usul \AksakSemai 10/8
  \repeat unfold 1 { \AksakSemaiPattern }
}

%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\PencgahText \SazSemaisiText}
  titleLC = \markup {\PencgahTextLC \SazSemaisiTextLC}
  formUC = \SazSemaisiText
  formLC = \SazSemaisiTextLC
  subtitleText = \markup {""}
  composername = \DimitrieCantemir
  composerdate = \DimitrieCantemirDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \AksakSemaiText}
  tempopiece = \markup {""}
  musicsource = \markup {""}
  scribe = "Adam Good"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {""}
}

\paper {
  ragged-last-bottom = ##t %t is default
  %system-system-spacing.basic-distance = #17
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
      \new DrumStaff { \kudumStaff \UsulFormPatternOne }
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

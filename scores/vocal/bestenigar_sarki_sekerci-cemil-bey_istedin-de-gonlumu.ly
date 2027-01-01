\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

% The brackets over the endings have no numbers in the source.

istedinDe = \relative c' {
  \sourceStaff "69.9" fb4. dfb'4 dfb8[ c] bfc4 a8 |
  g4 a8 bfc4 c e8[ dfb c] |
  dfb8[ c bfc] bfc[ a] a4 g fb8 |
  fb4 fb8 fb4 fb8[ eb] fb4. |
  fb4 g8 a4 bfc c bfc8 |
  \sourceStaff "69.10" c8[ dfb e f g] a[ g f e dfb] |
  c4 bfc8 a[ bfc] c[ bfc] c4. |
  \MyVolta ""
  c8[ e dfb c bfc] a[ bfc] c4. |
  \MyVoltaOff
  \bar "||"
}

% The source has no opening repeat sign here, only the closing one after the first
% ending
sectionTwo = \relative c'' {
  \CustomSegno "" ""
  \sourceStaff "69.10" e4. dfb4 c bfc a8 |
  g4 a8 bfc4 c e8[ dfb c] |
  f8[ e dfb] dfb[ c] c4 bfc a8 |
  \sourceStaff "69.11" a8[ bfc] dfb[ c bfc] a[ g] a[ bfc c] |
  dfb4 c8 bfc4 c bfc8 a4 |
  g4 a8 bfc4 c bfc a8 |
  a4 g8 g[ fb] fb[ eb] fb4. |
  \MyVolta ""
  c'8[ e dfb c bfc] a[ bfc] c4. \bar ":|." |
  \MyVoltaNext ""
  % This bar has only eight eighth notes in the source
  \set Timing.measureLength = #8/8
  g'8[ fb e] fb[ g] a4. |
  \set Timing.measureLength = #10/8
  \MyVoltaOff
  \bar "||"
}

sectionThree = \relative c'' {
  \sourceStaff "69.12" g'4. a4 a8[ g] fb[ g a] |
  % The dot on the first note is missing in the source
  g4. a8[ a] a4 bfc4. |
  g4. bfc4 a g fb8 |
  fb4 fb8 fb4 fb8[ e] fb4. |
  g4 fb8 e4 f e8 d4 |
  c8[ dfb e f g] a[ g f e dfb] |
  \MyVolta ""
  % The source has a thick barline after this ending, without repeat dots
  \sourceStaff "69.13" dfb8[ c bfc a bfc] c[ bfc] c4. \bar "." |
  \MyVoltaNext ""
  c8[ e dfb c bfc] a[ bfc] c4 bfc8 |
  \MyVoltaOff
  \bar "||"
}

% The source has only the closing repeat sign
sectionFour = \relative c' {
  \CustomSegno "" ""
  \sourceStaff "69.13" fb4 g8 a4 bfc c bfc8 |
  c8[ dfb e f g] e[ dfb c dfb c] |
  c8[ dfb e f g] a[ g f e dfb] |
  \sourceStaff "69.14" c8[ e dfb c bfc] a[ bfc] c4 bfc8 |
  dfb4 ~ dfb4. ~ dfb4 c \tuplet 3/2 { bfc16[( a bfc)] } |
  c4( c4. c8)[ bfc] a4 g8 |
  % The flag on the second note is missing in the source
  fb4 fb8 dfb'4 c8[ bfc] a4 g8 |
  % The dot on the last note is missing in the source
  fb8[ g] bfc[ a g] fb[ e] fb4. |
  \bar ":|."
}

barlinesForm = { }

breaksForm = {
  % istedinDe
  \repeat unfold 2 { s8*10*4 \break }
  % sectionTwo
  s8*10*4 \break
  s8*10*4 s8*8 \break
  % sectionThree
  \repeat unfold 2 { s8*10*4 \break }
  % sectionFour
  \repeat unfold 2 { s8*10*4 \break }
}

melodyForm = {
  \Curcuna
  \key fb \bestenigar
  \istedinDe \sectionBreak
  \sectionTwo \sectionBreak
  \sectionThree \sectionBreak
  \sectionFour
}

poem = \markuplist {
  \vspace #1
  \fill-line {
    \column {
      "İstedin de gönlümü verdim sana"
      "Her ne mümkünse sana ettim fedâ"
      \vspace #0.3
      \italic "Miyân"
      "Âh neler ettin neler sonra bana"
      "Bilmedin kadri yazık ey bî-vefâ"
      "Âh neler ettin neler sonra bana"
    }
  }
  \vspace #1.5
}

usulCreate = {
  %\CurcunaPattern
}

melodyFormMidi = {}

usulFormMidi = {}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\BesteNigarText \SarkiText}
  titleLC = \markup {\BesteNigarTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {"(İstedin de gönlümü verdim sana – Πεστενκιάρ είς τιτήμ)"}
  composername = \SekerciCemilBey
  composerdate = \SekerciCemilBeyDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \CurcunaText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book II, p. 69"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 26, 2026"}
}

\paper {
  markup-system-spacing.padding = #3
}

\book {
  \score {
    <<
      \new Staff <<
        \new Voice = "barlinesForm" <<
          \barlinesForm
        >>
        \new Voice = "breaksForm" <<
          \breaksForm
        >>
        \new Voice = "melodyForm" \transpose d d <<
          \StaffOverrides \melodyForm
        >>
      >>
      %\new DrumStaff << \kudumStaff \UsulForm >>
    >>
    \layout {
    }
  }
  \poem
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%

haneOne = \relative c' {
  \CustomSegno "I. Hâne ve Mülâzime" \DuyekText
  \repeat volta 2 {
    a'8 e'4 d8 e2 |
    a,4 g'16 fb e4 d8 e16 d e c d4 |
    d16 c d e d8 c d4 e8 d16 c bfc c d e d4 |
    d16 e d8 c d e d c d16 e d8 e16 d e8 d16 c c bfc a8 |
    a'4 g16 fb e4 d8 e8 d16 c c8 bfc4 a8~ a2-\MyRehearse #'(-0.0 . -2.0) "(Fine)" |
  }
}

haneTwo = \relative c' {
  \Hane "II." ""
  \repeat volta 2 {
    a''8 b a fb16 g a4 g16 fb e fb |
    d4 c'8 bfc?4 a8 bfc16 a bfc g a4 |
    g16 fb g a g8 c8~ c bfc4 a8 bfc16 a bfc g a4 |
    a16 bfc a8 g a bfc a g a16 bfc a8 bfc16 a bfc8 a16 g g fb e8 |
    c'4. bfc4 a8 bfc a16 g g8 fb4 e8~ e2-\MySegno #'(-0.0 . -0.0) |
  }
}

haneThree = \relative c' {
  \Hane "III." ""
  \repeat volta 2 {
    e'8 fc e db e2 |
    e4 a8 gb4 e8 fc16 gb fc gb e4 |
    e8 fc e a gb4. e8 fc16 gb fc gb e4 |
    e16 fc e8 fc e db e fc db16 e db8 e fc e f4 |
    e4 fc8 e4 a8~ a gb8 fc e fc gb e2-\MyRehearse #'(-1.0 . -2.0) "D.S. al fine" |
  }
}

% Nim Zencîr, 60/8, is these five usuls in turn. They're grouped as in the library, with a dotted
% barline between the parts of each.
duyek = #'((1 2 1) (2 2))
nimFahte = #'((2 2 2) (2 2))
nimCenber = #'((2 1 1) (2 2 2) (1 1))
devriRevan = #'((2 1 2 2) (1 2 2 2))
nimBerefsan = #'((2 1) (2 1 2) (2 2) (2 2))

usulMark =
#(define-music-function (name) (string?)
   #{ \mark \markup \italic \fontsize #-1 #name #})

barlinesForm = {
  % The first hâne names each usul.
  \usul \duyek 8/8 s8*8
  \usulMark \NimFahteText \usul \nimFahte 10/8 s8*10
  \usulMark \NimCenberText \usul \nimCenber 12/8 s8*12
  \usulMark \DevriRevanText \usul \devriRevan 14/8 s8*14
  \usulMark \NimBerefsanText \usul \nimBerefsan 16/8 s8*16
  \repeat unfold 2 {
    \usul \duyek 8/8 s8*8
    \usul \nimFahte 10/8 s8*10
    \usul \nimCenber 12/8 s8*12
    \usul \devriRevan 14/8 s8*14
    \usul \nimBerefsan 16/8 s8*16
  }
}

% Each cycle takes three lines: 8+10, 12+14 and 16.
breaksForm = {
  \autoLineBreaksOff
  \repeat unfold 3 { s8*18 \break s8*26 \break s8*16 \break }
}

% The whole cycle in brackets, before the first usul's own time signature
cycleTime = \markup \concat {
  \parenthesize \compound-meter #'(60 8)
  \hspace #0.4
  \compound-meter #'(8 8)
}

melodyForm = {
  \once \override Staff.TimeSignature.stencil = #ly:text-interface::print
  \once \override Staff.TimeSignature.text = \cycleTime
  \key a \huseyni
  \bar ".|:"
  \haneOne
  \haneTwo
  \haneThree
}

% The usul, once under the first cycle. Not printed for now: to show it, uncomment the DrumStaff
% below. Each pattern fits the \usul before it. The longer usuls' patterns stand for their short
% forms, in shorter notes.
usulForm = {
  \usul \duyek 8/8 \DuyekPattern
  \usul \nimFahte 10/8 \LenkFahtePattern
  \usul \nimCenber 12/8 \CenberPattern
  \usul \devriRevan 14/8 \AyinDevriRevaniPattern
  \usul \nimBerefsan 16/8 \BerefsanPattern
}

%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\HuseyniText \PesrevText}
  titleLC = \markup {\HuseyniTextLC \PesrevTextLC}
  formUC = \PesrevText
  formLC = \PesrevTextLC
  subtitleText = \markup {""}
  composername = \MuzafferSaatciMustafa
  composerdate = \MuzafferSaatciMustafaDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \NimZencirText}
  tempopiece = \markup {""}
  musicsource = \markup {""}
  scribe = "Adam Good"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {""}
}

\paper {
  ragged-last-bottom = ##t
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
      %\new DrumStaff { \kudumStaff \usulForm }
    >>
    \layout {
      \context { \Score \override SpacingSpanner.base-shortest-duration = #(ly:make-moment 1/16) }
    }
  }
}

%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%

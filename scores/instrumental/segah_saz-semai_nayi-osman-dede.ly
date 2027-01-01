\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%

haneOne = \relative c' {
  \Hane "I." ""
  \repeat volta 2 {
    bfc'4 ab8 g4 bfc8 c16 bfc ab4 g8 |
    bfc4 ab8 bfc16 c bfc8 c16 d c8 d4 r8 |
    d4 c8 d4 bfc16 c bfc8 c4 d8 |
  }
  \alternative {
    {
      bfc4 efc8 d c bfc c d4 r8 |
    }
    {
      bfc4 c8 bfc ab g ab bfc4 r8 |
    }
  }
}

teslim = \relative c' {
  \CustomSegno "Teslim" ""
  \repeat volta 2 {
    fb'4 eb8 d4 g4 fb eb8 |
    d4 c8 d4 c8 bfc a4 g8 |
    d'4 c8 d4 bfc c d8 |
  }
  \alternative {
    {
      bfc4 c8 d4 eb fb r8 |
    }
    {
      bfc,4 c8 bfc ab g ab bfc4 r8-\MyRehearse #'(-2.0 . -2.0) "(Fine)" |
    }
  }
}

haneTwo = \relative c' {
  \Hane "II." ""
  g''4 ab8 g16 fb g ab g8 ab bfc4 r8 |
  ab8 bfc c8 c bfc ab bfc g4 r8 |
  g4 ab8 g16 ab g8 ab bfc g4 ab8 |
  bfc4 c8 bfc ab g ab bfc4 r8-\MySegno #'(2.0 . 2.0) |
}

haneThree = \relative c' {
  \Hane "III." \YurukSemaiText
  bfc'8 c bfc ab bfc c bfc ab bfc4. r8 |
  ab8 bfc c d bfc c ab bfc g4. r8 |
  ab8 bfc ab g ab bfc ab g ab4. r8 |
  g8 ab bfc c bfc ab g ab bfc4. r8 |
  \bar "||"
  bfc8 c bfc c d4. efc8 f4 efc |
  d c bfc4. ab8 g4. r8 |
  d'4 c d4. bfc8 c4 d |
  bfc2~ bfc4 g8 ab bfc4. r8-\MyRehearse #'(-8.0 . -2.0) "D.S. al fine" |
}

barlinesForm = { }

breaksForm = { }

melodyForm = {
  \usul \AksakSemai 10/8
  \key bfc \segah
  \haneOne \bar ".|:-||" \break
  \teslim \bar "|." \break
  \haneTwo \bar "||" \break
  \usul \SenginSemai 6/4
  \haneThree \bar "||"
}

%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\SegahText \SazSemaisiText}
  titleLC = \markup {\SegahTextLC \SazSemaisiTextLC}
  formUC = \SazSemaisiText
  formLC = \SazSemaisiTextLC
  subtitleText = \markup {""}
  composername = \NayiOsmanDede
  composerdate = \NayiOsmanDedeDATE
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
    >>
    \layout {
      \context { \Score \override SpacingSpanner.base-shortest-duration = #(ly:make-moment 1/64) }
    }
  }
}

%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%

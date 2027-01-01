\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

haneOne = \relative c'' {
  \Hane "I." ""
  \sourceStaff "1.1" fb4 fb16 eb fb4
  \question "Source 1.1: no sign on this high A, nor on those of bars 3, 5 and 19, though the makam has A sharp; could be A sharp" { g16 a g fb }
  eb4 r8 |
  g16 fb8 g16 eb d cb8. eb16 d cb bfc ab bfc4 cb8 |
  d8 eb fb g eb \sourceStaff "1.2" fb g a4 g8 |
  fb4 fb16 eb fb8. g16 fb eb d eb fb4 r8 |
}

teslim = \relative c'' {
  \CustomSegno "Teslîm" ""
  \sourceStaff "1.3" eb16 fb8 eb16 fb eb fb4 r16 a g fb eb4 r8 |
  d16 eb8 d16 eb d eb8. fb16 g8 fb16 eb d8 cb eb |
  d4 eb16 d cb8. eb16 \sourceStaff "1.4" d cb bfc ab bfc4 d8 |
  cb8 d bfc cb ab bfc g ab4 g8 |
  fb4 cb'16 bfc ab4 bfc16 ab g ab fb4 g8 |
  ab8 bfc
  \question "Source 1.4: no sign on this C; could be C natural" cb
  ab fb g ab fb4 r8 |
}

haneTwo = \relative c'' {
  \Hane "II." ""
  \sourceStaff "1.5" fb,4 ab16 bfc cb4 fb,16 g ab bfc cb4 r8 |
  cb4 bfc8 cb16 d cb bfc d cb bfc ab bfc4 ab8 |
  bfc4 g8 bfc16 cb bfc ab bfc8 cb16 d cb bfc ab8 g |
  \sourceStaff "1.6" ab8. cb16 bfc cb ab8. bfc16 ab g g fb
  \question "Source 1.6: the number after Teslîm here, in 1.8 and in 1.10 is read as 12, for the 12 bars of 5/8 of the teslîm; could be 2, for twice" fb4
  r8 |
}

haneThree = \relative c''' {
  \Hane "III." ""
  \sourceStaff "1.7" bfc4 bfc16 cb bfc4 d16 cb bfc ab bfc4 r8 |
  ab16 bfc8 ab16 bfc ab bfc8.
  \question "Source 1.7: no sign on this C; could be C natural" cb16
  d8 cb16 bfc ab4 r8 |
  ab4 fb8 g ab bfc cb16 d cb bfc ab8 r |
  \sourceStaff "1.8" ab4 ab16 g fb8 eb d eb fb4 r8 |
}

haneFour = \relative c'' {
  \Hane "IV." ""
  \sourceStaff "1.9" fb4 eb8 fb4 g8 a g fb eb4 r8 |
  fb8 eb d eb fb g fb eb d cb4 r8 |
  fb8 eb d cb4 fb8 eb d cb d4 r8 |
  \sourceStaff "1.10" fb8 eb d cb4 fb8 eb d cb bfc4 r8 |
  ab4 bfc8 cb4 d8 bfc4 cb8 ab4 r8 |
  fb4 g8 ab4 fb8 g4 eb8 fb4 r8 |
}

% The source doesn't write the teslim again: it only has the word, in an empty bar.
teslimCue = {
  \cadenzaOn
  s2^\markup \translate #'(1 . 0) {
    \normalsize \musicglyph "scripts.segno" \raise #0.5 \italic "Teslîm"
  }
  \cadenzaOff
}

% The headings of the source in Ottoman letters, each for the length of its section.
sectionsOttoman = \lyricmode {
  \override LyricText.self-alignment-X = #LEFT
  "خانه ١"4*20
  "تسليم"4*30
  "خانه ٢"4*20
  "تسليم ١٢"2
  "خانه ٣"4*20
  "تسليم ١٢"2
  "خانه ٤"4*36
  "تسليم ١٢"2
}

barlinesForm = { }

breaksForm = {
  % haneOne, teslim
  \repeat unfold 5 { s8*20 \break }
  % haneTwo, haneThree, each with the teslim after it
  \repeat unfold 2 {
    s8*20 \break
    s8*20 s2 \break
  }
  % haneFour
  \repeat unfold 2 { s8*24 \break }
}

melodyForm = {
  \AksakSemai
  \key fb \evcara
  \bar ".|:"
  \repeat volta 2 {
    \haneOne \bar "||"
    \teslim
  }
  \repeat volta 2 {
    \haneTwo \bar "||"
    \teslimCue
  }
  \repeat volta 2 {
    \haneThree \bar "||"
    \teslimCue
  }
  % The source doesn't name the usul of this hâne
  \time 12/8
  \repeat volta 2 {
    \haneFour
  }
  \teslimCue \bar "|."
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\EvcaraText \SazSemaisiText}
  titleLC = \markup {\EvcaraTextLC \SazSemaisiTextLC}
  formUC = \SazSemaisiText
  formLC = \SazSemaisiTextLC
  subtitleText = \markup {""}
  subtitleOttoman = "اوج ارا ساز سماعيسى"
  composername = \MusahibAbdiBey
  composerdate = \MusahibAbdiBeyDATE
  composerfield = \markup \right-column {
    \line {\MuzikText \composername \composerdate}
    \override #'(font-name . "Dragomuse Rika") \fontsize #3 "مصاحب حضرت شهريارى عبدى بك مرحوم"
  }
  poetname = \markup {""}
  usulname = \markup {\UsuluText \AksakSemaiText}
  tempopiece = \markup \override #'(font-name . "Dragomuse Rika") \fontsize #3 "اصولى اقصاق"
  musicsource = \markup {"Şamlı Selim, Vezneciler No. 73 (S.E. 0578)"}
  % Where to find it. These two aren't printed.
  sourcelink = "https://divanmakam.com/forum/saz-semaisi-abdi-bey-musahib-evcara.43998/"
  sourcefile = "Saz Semaisi - Abdi Bey (Musahib) - Evcara - v1.pdf"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"January 1, 2027"}
}

\paper {
  ragged-last-bottom = ##t
}

\book {
  \score {
    <<
      \new Lyrics \with \OttomanLyrics \sectionsOttoman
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
    >>
    \layout {
    }
  }
  \markup \fill-line {
    \null
    \override #'(font-name . "Dragomuse Rika") \fontsize #2 "شامى سليم — وزبه جيلرده نومرو ٧٣"
  }
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

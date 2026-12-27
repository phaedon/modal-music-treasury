\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

% One syllable is held from the note before \Mel to the note before \Son. The source has
% no slurs, so these print nothing.
Mel = \melisma
Son = \melismaEnd

% Between \Saz and \Soz the instruments play alone, so the notes take no words.
% \Saz goes after the note that carries the last syllable.
Saz = {
  \melisma
  \SpanTextUp "(SAZ)"
}
Soz = \melismaEnd

zevkimHevesim = \relative c'' {
  % Source page 1
  a4 g' fb8 \Mel d \Son e \Mel fb \Son a8. \Mel g16 fb e d8 \Son |
  c8 \Mel d c16 bfc a bfc \Son c8 \Mel d \Son e \Mel e16 d \Son d2 |
  d4 \Mel \slashedGrace g8 fb16. e32 fb8 e4 \slashedGrace a8 g16. fb32 g8 fb8. e16 d4 \Son |
  a'8 \Mel g16 fb e fb32 a g16 fb \Son c'32 \Mel bfc a8 g16 \Son a32 \Mel g fb8 e16 \Son e2 |
  % No words here in the source, but no "saz" either.
  \Mel a16 bfc8 a32 g a16 bfc bfc c a g g a g fb32 e fb16 g e2 |
}

acSineni = \relative c''' {
  \repeat volta 2 {
    \Son a4 g32 \Mel fb e16 d8 \Son e32 \Mel fb g16 a8 \Son c32 \Mel bfc a16~ a16. g32 \Son
    g32 \Mel fb g16 e4 d16 c \Son |
    f4. \Mel e8 \Son e16 \Mel d8 e16 \Son d \Mel c32 bfc a16 bfc \Son c8 \Mel d4. \Son |
    d4 \Mel g32 fb e16 fb8 g16 fb g8 \Son a4 \Mel c16 bfc a g f e d8 \Son |
    % The last note is a quarter in the source, which leaves the bar one quarter short.
    g32 \Mel fb g16 a8 d,32 c d16 e8 c32 bfc c16 d16. c32 \Son d \Mel c bfc16 bfc16. a32 \Son a2 |
  }
  \alternative {
    {
      \Saz \Triplet { g'8\startTextSpan fb e } a4 \Triplet { g8 fb e } fb g e2\stopTextSpan |
    }
    {
      \SpanTextUp "(SAZ)" a,4\startTextSpan a' a8 bfc16 g fb e d8 a'2\stopTextSpan |
    }
  }
}

sevmezseSeni = \relative c''' {
  \Soz g8. \Mel a16 \Son a8 \Mel bfc \Son c \Mel bfc16 a \Son g8 \Mel fb16 e \Son c'4. \Mel bfc32 a bfc16 \Son |
  c8 \Mel bfc32 a bfc16 c8. bfc16 \Son d4 c8 \Mel bfc \Son c16 \Mel bfc a4. \Son |
  a8 \Mel bfc bfc d \Son c16 \Mel bfc a g \Son fb \Mel e d8 \Son a' \Mel bfc4 a16 g |
  % Source page 2
  g8 a4 g16 fb fb8. e16 g8 fb16 e \Son e2 |
  % No words here in the source, but no "saz" either.
  \Mel a16 bfc8 a32 g a16 bfc bfc c a g g a g fb32 e fb16 g e2 \Son |
}

araNagme = \relative c''' {
  \mark \markup \small "Aranağme"
  % The source opens a repeat here, but never closes it.
  \bar ".|:-|"
  \Mel g16 fb g8 e d16 e d8 c16 d bfc8 a16 c bfc4. fb'8 |
  \Triplet { g8 fb e } a4 \Triplet { g8 fb e } fb g e2 |
  \Triplet { d8 e fb } \Triplet { g fb g } \Triplet { a g a } \Triplet { c bfc a } \Triplet { g fb e } d4 |
  c16 d e d e c8. d16 bfc8. c8 d16 e e d c bfc a4 \Son |
}

BarlinesForm = { }

TheBreaks = {
  % zevkimHevesim
  s4*6*2 \break
  s4*6*2 \break
  s4*6 \break
  % acSineni
  s4*6*2 \break
  s4*6*2 \break
  % The two endings
  s4*6*2 \pageBreak
  % sevmezseSeni
  s4*6*2 \break
  s4*6*2 \break
  s4*6 \break
  % araNagme
  s4*6*2 \break
  s4*6*2
}

MelodyForm = {
  \SenginSemai
  \key a \huseyni
  \zevkimHevesim \bar "||"
  \acSineni \bar "||"
  \sevmezseSeni
  \araNagme \bar "||"
}

LyricsOne = {
  \new Lyrics \lyricsto "MelodyForm" {
    % zevkimHevesim
    Zev -- kim he -- ve -- sim __ hep __ sen __ i -- le pür __ e -- lem __ ol -- sun
    % acSineni
    Aç sî -- ne -- ni __ bir __ ker -- re __ da -- ha __ gön -- lüm __ hoş __ ol -- sun
    % sevmezseSeni
    Sev -- mez -- se __ se -- ni __ kal -- b-i ha -- râb __ hûn __ i -- le __ dol -- sun
  }
}

LyricsTwo = {\new Lyrics \lyricsto "MelodyForm" { _ }}

LyricsThree = {\new Lyrics \lyricsto "MelodyForm" { _ }}

LyricsPrint = \markuplist {
  \vspace #1
  \line {
    \column {
      "Zevkim hevesim hep sen ile pür-elem olsun"
      "Aç sîneni bir kerre daha gönlüm hoş olsun"
      "Sevmezse seni kalb-i harâb hûn ile dolsun"
      "Billâhi senin uğruna bu can heder olsun"
    }
  }
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\HuseyniText \SarkiText}
  titleLC = \markup {\HuseyniTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {"(Zevkim hevesim hep sen ile)"}
  composername = \AlekoBacanos
  composerdate = \AlekoBacanosDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \SenginSemaiText}
  tempopiece = \markup {""}
  musicsource = \markup {"TDV İSAM Kütüphanesi, Cüneyd Kosal Arşivi, No: KD-57/15"}
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 27, 2026"}
}

\paper {
  ragged-bottom = ##t
  system-system-spacing.basic-distance = #18
  score-system-spacing =
  #'((basic-distance . 12)
     (minimum-distance . 6)
     (padding . 1)
     (stretchability . 12))
}

\book {
  \score {
    <<
      \new Staff <<
        \new Voice = "BarlinesForm" <<
          \BarlinesForm
        >>
        \new Voice = "BreaksForm" <<
          \TheBreaks
        >>
        \new Voice = "MelodyForm" \transpose d d <<
          \StaffOverides \MelodyForm
        >>
        \LyricsOne \LyricsTwo \LyricsThree
      >>
      %\new DrumStaff << \kudumstaff \UsulForm >>
    >>
    \layout {
      \context {
        \Lyrics
        \override LyricSpace.minimum-distance = #0.9
        \override LyricHyphen.minimum-distance = #0.6
      }
    }
  }
  \LyricsPrint
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

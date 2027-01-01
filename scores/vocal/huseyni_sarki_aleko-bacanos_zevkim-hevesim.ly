\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

% One syllable is held from the note before \mel to the note before \son. The source has
% no slurs, so these print nothing.
mel = \melisma
son = \melismaEnd

% Between \saz and \soz the instruments play alone, so the notes take no words.
% \saz goes after the note that carries the last syllable.
saz = {
  \melisma
  \SpanTextUp "(SAZ)"
}
soz = \melismaEnd

zevkimHevesim = \relative c'' {
  \sourceStaff "1.1" a4 g' fb8 \mel d \son e \mel fb \son a8. \mel g16 fb e d8 \son |
  c8 \mel d c16 bfc a bfc \son c8 \mel d \son e \mel e16 d \son d2 |
  d4 \mel \slashedGrace g8 fb16. e32 fb8 e4 \slashedGrace a8 g16. fb32 g8 \sourceStaff "1.2" fb8. e16 d4 \son |
  a'8 \mel g16 fb e fb32 a g16 fb \son c'32 \mel bfc a8 g16 \son a32 \mel g fb8 e16 \son e2 |
  % No words here in the source, but no "saz" either.
  \mel a16 bfc8 a32 g a16 bfc bfc c a g g a \sourceStaff "1.3" g fb32 e fb16 g e2 |
}

acSineni = \relative c''' {
  \repeat volta 2 {
    \sourceStaff "1.3" \son a4 g32 \mel fb e16 d8 \son e32 \mel fb g16 a8 \son c32 \mel bfc a16~ a16. g32 \son
    g32 \mel fb g16 e4 d16 c \son |
    f4. \mel e8 \son e16 \mel d8 e16 \son d \mel c32 bfc a16 bfc \son \sourceStaff "1.4" c8 \mel d4. \son |
    \question "Source 1.4: the syllables of gönlüm look like گوى and نوم here. The poem on page 2 has گوڭلم instead, and that is used"
    d4 \mel g32 fb e16 fb8 g16 fb g8 \son a4 \mel c16 bfc a g f e d8 \son |
    % The last note is a quarter in the source, which leaves the bar one quarter short.
    g32 \mel fb g16 a8 d,32 c d16 e8 c32 bfc c16 d16. c32 \son d \mel c bfc16 bfc16. a32 \son a2 |
  }
  \alternative {
    {
      \sourceStaff "1.5" \saz \Triplet { g'8\startTextSpan fb e } a4 \Triplet { g8 fb e } fb g e2\stopTextSpan |
    }
    {
      \sourceStaff "1.5" \SpanTextUp "(SAZ)" a,4\startTextSpan a' a8 bfc16 g fb e d8 a'2\stopTextSpan |
    }
  }
}

sevmezseSeni = \relative c''' {
  \sourceStaff "1.5" \soz g8. \mel a16 \son a8 \mel bfc \son c \mel bfc16 a \son g8 \mel fb16 e \son c'4. \mel bfc32 a bfc16 \son |
  \sourceStaff "1.6" c8 \mel bfc32 a bfc16 c8. bfc16 \son d4 c8 \mel bfc \son c16 \mel bfc a4. \son |
  a8 \mel bfc bfc d \son c16 \mel bfc a g \son fb \mel e d8 \son a' \mel bfc4 a16 g |
  \sourceStaff "2.1" g8 a4 g16 fb fb8. e16 g8 fb16 e \son e2 |
  % No words here in the source, but no "saz" either.
  \mel a16 bfc8 a32 g a16 bfc bfc c a g g a g fb32 e fb16 g e2 \son |
}

aranagme = \relative c''' {
  \mark \markup \small "Aranağme"
  % The source opens a repeat here, but never closes it.
  \bar ".|:-|"
  \sourceStaff "2.2" \mel g16 fb g8 e d16 e d8 c16 d bfc8 a16 c bfc4. fb'8 |
  \Triplet { g8 fb e } a4 \Triplet { g8 fb e } fb g e2 |
  \Triplet { d8 e fb } \Triplet { g fb g } \Triplet { a g a } \Triplet { c bfc a } \sourceStaff "2.3" \Triplet { g fb e } d4 |
  c16 d e d e c8. d16 bfc8. c8 d16 e e d c bfc a4 \son |
}

barlinesForm = { }

breaksForm = {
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
  % aranagme
  s4*6*2 \break
  s4*6*2
}

melodyForm = {
  \usul \SenginSemai 6/4
  \key a \huseyni
  \zevkimHevesim \bar "||"
  \acSineni \bar "||"
  \sevmezseSeni
  \aranagme \bar "||"
}

verseOne = {
  \new Lyrics \lyricsto "melodyForm" {
    % zevkimHevesim
    Zev -- kim he -- ve -- sim __ hep __ sen __ i -- le pür __ e -- lem __ ol -- sun
    % acSineni
    Aç sî -- ne -- ni __ bir __ ker -- re __ da -- ha __ gön -- lüm __ hoş __ ol -- sun
    % sevmezseSeni
    Sev -- mez -- se __ se -- ni __ kal -- b-i ha -- râb __ hûn __ i -- le __ dol -- sun
  }
}

% The syllables above the notes in the source, here from left to right with the notes. The source mostly
% writes گ and ڭ as a plain ك, and leaves out the dot of خ in "harâb".
verseOneOttoman = {
  \new Lyrics \with \OttomanLyrics \lyricsto "melodyForm" {
    % zevkimHevesim
    ذو قم ه وه سم هپ سن اى له پر ا لم اول سون
    % acSineni
    آچ سى نه ڭى بر كر ره د ها گوڭ لم خوش اول سون
    % sevmezseSeni
    سو مز سه سه نى قل بى خ راب خون اى له دول سون
  }
}

% The source has the whole poem on page 2.
poem = \markuplist {
  \vspace #1
  \OttomanVerses {
    \OttomanVerse "Zevkim hevesim hep sen ile pür-elem olsun" "ذوقم هوسم هپ سن ايله پر الم اولسون"
    \OttomanVerse "Aç sîneni bir kerre daha gönlüm hoş olsun" "آچ سينه ڭى بر كره دها گوڭلم خوش اولسون"
    \OttomanVerse "Sevmezse seni kalb-i harâb hûn ile dolsun" "سومزسه سنى قلب خراب خون ايله دولسون"
    \OttomanVerse "Billâhi senin uğruna bu can heder olsun" "بالله سنڭ اوغرنه بو جان هدر اولسون"
  }
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\HuseyniText \SarkiText}
  titleLC = \markup {\HuseyniTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {"(Zevkim hevesim hep sen ile)"}
  subtitleOttoman = "ذوقم هوسم هپ سن ايله"
  composername = \AlekoBacanos
  composerdate = \AlekoBacanosDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \SenginSemaiText}
  tempopiece = \markup {""}
  musicsource = \markup {"TDV İSAM Kütüphanesi, Cüneyd Kosal Arşivi, No: KD-57/15"}
  % Where to find it. These two aren't printed.
  sourcelink = "https://divanmakam.com/forum/zevkim-hevesim-hep-sen-ile-pur-elem-olsun-a-aleko-bacanos-kemencevi-huseyni.39518/"
  sourcefile = "Zevkim Hevesim Hep Sen ile Pür-elem Olsun(A) - Aleko Bacanos - Kemençevi - Hüseyni - v13.pdf"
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
        \new Voice = "barlinesForm" <<
          \barlinesForm
        >>
        \new Voice = "breaksForm" <<
          \breaksForm
        >>
        \new Voice = "melodyForm" \transpose d d <<
          \StaffOverrides \melodyForm
        >>
        \verseOne \verseOneOttoman
      >>
      %\new DrumStaff << \kudumStaff \UsulForm >>
    >>
    \layout {
      \context {
        \Lyrics
        \override LyricSpace.minimum-distance = #0.9
        \override LyricHyphen.minimum-distance = #0.6
      }
    }
  }
  \poem
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

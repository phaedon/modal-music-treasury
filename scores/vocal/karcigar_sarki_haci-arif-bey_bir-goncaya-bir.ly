\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

% Between \saz and \soz the instruments play alone, so the notes take no words.
% \saz goes after the note that carries the last syllable.
saz = {
  \melisma
  \SpanTextUp "(SAZ)"
}
soz = \melismaEnd

birGoncaya = \relative c'' {
  \sourceStaff "33.1" c4 d d efb16 d efb fb d4. c8 |
  c8. bfc16 fb' efb d c c8. bfc16 d c bfc a a2 |
  \sourceStaff "33.2" bfc8 c d4 efb8. d16 c4 d8 c16 bfc fb'8 efb16 d |
  d2 \saz d8.\startTextSpan c16 bfc8 c d8. efb16 d c d8\stopTextSpan | \soz
  \bar "||"
}

derdiIki = \relative c'' {
  \sourceStaff "33.2" d4 efb fb g a4. g8 |
  \sourceStaff "33.3" fb8 g4 g16 fb fb8. efb16 efb8. d16 g fb efb d c4 |
  fb8 g a a16 g g8. fb16 fb8.
  efb16 efb8 d16 efb fb8 efb16 d |
  \sourceStaff "33.4" d2 \saz d8.\startTextSpan c16 bfc a bfc c d8. efb16 d c d8\stopTextSpan | \soz
  \bar "||"
}

derdiIkiTekrar = \relative c'' {
  \sourceStaff "33.4" c8. d16 d4 d d g16 fb efb d c4 |
  \sourceStaff "33.5" bfc8 c16 d efb8 d16 c c8. bfc16 c bfc bfc a a2 |
  g'8. fb16 efb8. d16 d8. efb16 d c8 bfc16 bfc8 a c bfc16 a |
  \sourceStaff "33.6" a4 \saz a'8\startTextSpan bfk a8. g16 a g g f g2\stopTextSpan | \soz
  \bar "||"
}

matemzede = \relative c'' {
  \sourceStaff "33.6" f4 g g8. f16
  e8 g f g f
  efc8 |
  d4. efc8 c4 g'8 a16 g
  g2 |
  \sourceStaff "33.7" f8. efc16 d4 efc8. d16 bfk' a g8 f8. efc16 f efc efc d |
  d2 \saz d8.\startTextSpan c16 bfc a bfc c d4 d16 c d8\stopTextSpan | \soz
  \bar "||"
}

birAhIle = \relative c'' {
  \sourceStaff "33.8" d4 efb fb g a4. g8 |
  fb8 g4 g16 fb fb8. efb16 efb8 d g16 fb efb d c4 |
  fb8 g a a16 g g8. fb16 fb8. efb16 efb8 d fb efb16 d |
  \sourceStaff "33.9" d2 \saz d8.\startTextSpan c16 bfc8 c d8. efb16 d c d8\stopTextSpan | \soz
  \bar "||"
}

birAhIleTekrar = \relative c'' {
  \sourceStaff "33.9" c4 d d d8 efb g16 fb efb d c4 |
  c8. bfc16 fb' efb d c c8. bfc16 \sourceStaff "33.10" c bfc bfc a a8. c16 bfc a g8 |
  g'8. fb16 efb8. d16 d8. c16 c8. bfc16 bfc8 a16 bfc c8 bfc16 a |
  a4 \saz efb'16\startTextSpan d c8 c8. bfc16 bfc8. a16 a2\stopTextSpan | \soz
  \bar "||"
}

aranagme = \relative c'' {
  \mark \markup \small "Aranağmesi"
  \sourceStaff "34.1" fb8 g a bfk16 c a8. g16 g a g fb fb8. g16 fb g fb efb |
  d8. efb16 fb8 g16 a fb8. efb16 fb efb efb d d4 r |
  \sourceStaff "34.2" d8. efb16 fb8 g a bfc c d c16 bfk a g fb efb d c |
  c8. bfc16 fb' efb d c c8. bfc16 bfc c bfc a a2 |
  \bar "||"
}

barlinesForm = {
  \repeat unfold 28 { s1. }
}

breaksForm = {
  \repeat unfold 14 { s1.*2 \break }
}

melodyForm = {
  \usul \SenginSemai 6/4
  \key a \karcigar
  \birGoncaya \sectionBreak
  \derdiIki \sectionBreak
  \derdiIkiTekrar \sectionBreak
  \matemzede \sectionBreak
  \birAhIle \sectionBreak
  \birAhIleTekrar \sectionBreak
  \aranagme
}

% The source has no slurs. Each _ is a note that holds the syllable before it.
verseOne={
  \new Lyrics \lyricsto "melodyForm" {
    % birGoncaya
    Bir gon -- ca -- ya __ _ _ _ bir __ _
    hâ -- _ _ _ _ _ ra __ _ ni -- _ _ _ gâh
    ey -- _ _ le -- _ di bül -- _ _ _ _ _
    bül
    % derdiIki
    Der -- di i -- ki ol -- _
    du -- _ _ _ ğu -- _ na __ _ âh __ _ _ _ _
    ey -- _ _ _ _ le -- _ di __ _ bül -- _ _ _ _ _
    bül
    % derdiIkiTekrar
    Der -- _ di i -- ki ol -- _ _ _ _
    du -- _ _ _ _ _ ğu -- _ na __ _ _ _ âh
    ey -- _ _ _ le -- _ di __ _ _ bül -- _ _ _ _
    bül
    % matemzede
    Mâ -- tem -- ze -- _ de __ _ zan -- _ _ _
    net -- _ ti gö -- _ _ nül
    dû -- _ _ di __ _ si -- _ _ yâ -- _ _ _ _ _
    hı
    % birAhIle
    Bir â -- hi -- le gül -- _
    zâ -- _ _ _ rı __ _ si -- _ yâh __ _ _ _ _
    ey -- _ _ _ _ le -- _ di __ _ bül -- _ _ _ _
    bül
    % birAhIleTekrar
    Bir â -- hi -- le __ _ gül -- _ _ _ _
    zâ -- _ _ _ _ _ rı __ _ si -- _ _ _ yâh __ _ _ _ _
    ey -- _ _ _ le -- _ di __ _ bül -- _ _ _ _ _
    bül
  }
}

% The syllables as the source spells them, with its vowel signs. They run from left to right
% with the notes.
verseOneOttoman={
  \new Lyrics \with \OttomanLyrics \lyricsto "melodyForm" {
    % birGoncaya
    بر غون جه يه _ _ _ بر _
    خا _ _ _ _ _ ره _ نى _ _ _ گاه
    اى _ _ له _ دى بُل _ _ _ _ _
    بُل
    % derdiIki
    در دى ئى كى اول _
    دى _ _ _ غى _ نه _ آه _ _ _ _
    اَىْ _ _ _ _ له _ دى _ بُل _ _ _ _ _
    بُل
    % derdiIkiTekrar
    در _ دى ئى كى اول _ _ _ _
    دى _ _ _ _ _ غى _ نه _ _ _ آه
    اى _ _ _ له _ دى _ _ بُل _ _ _ _
    بُل
    % matemzede
    ما تم زه _ ده _ ظن _ _ _
    ايت _ دى گو _ _ ڭل
    دو _ _ دى _ سَى _ _ يا _ _ _ _ _
    هى
    % birAhIle
    بر آ هى له كُل _
    زا _ _ _ رى _ سِى _ ياه _ _ _ _
    اَىْ _ _ _ _ له _ دى _ بُل _ _ _ _
    بُل
    % birAhIleTekrar
    بر آ هى له _ كل _ _ _ _
    زا _ _ _ _ _ رى _ سى _ _ _ ياه _ _ _ _
    اَىْ _ _ _ له _ دى _ بُل _ _ _ _ _
    بُل
  }
}

poem = \markuplist {
  \vspace #1
  \OttomanVerses {
    \OttomanVerse "Bir goncaya bir hâra nigâh eyledi bülbül" "بر غنجه يه بر خاره نگاه ايلدى بلبل"
    \OttomanVerse "Derdi iki olduğuna âh eyledi bülbül" "دردى ايكى اولديغنه آه ايلدى بلبل"
    \OttomanVerse "Mâtemzede zannetti gönül dûd-i siyâhı" "ماتمزده ظن ايتدى گوڭل دود سياهى"
    \OttomanVerse "Bir âh ile gülzârı siyâh eyledi bülbül" "بر آه ايله گلزارى سياه ايلدى بلبل"
  }
}

usulCreate = {
  %\SenginSemaiPattern
}

melodyFormMidi = {}

usulFormMidi = {}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\KarcigarText \SarkiText}
  titleLC = \markup {\KarcigarTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {(Bir goncaya bir hâra nigâh eyledi bülbül)}
  subtitleOttoman = "بر غنجه يه بر خاره نگاه ايلدى بلبل"
  composername = \HaciArifBey
  composerdate = \HaciArifBeyDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \SenginSemaiText}
  tempopiece = \markup {""}
  musicsource = \markup {"Source: Cüneyt Kosal"}
  % Where to find it. These two aren't printed.
  sourcelink = "https://divanmakam.com/forum/bir-goncaya-bir-hare-nigah-eyledi-bulbul-arif-bey-haci-karcigar.6731/"
  sourcefile = "Bir goncaya bir hare nigah eyledi bülbül - Arif Bey (Hacı) - Karcığar - v2.pdf"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 30, 2026"}
}

\paper {
  ragged-last-bottom = ##t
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

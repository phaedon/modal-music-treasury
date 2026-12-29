\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulbreak=\breakUsulOff
SectionBreak=\breakSectionOn
measures={}

% The source has no slurs, only ties. Between \Tut and \Son a syllable is held, so the
% notes take no words. \Tut goes after the note that carries the syllable.
Tut = \melisma
Son = \melismaEnd

eyGaziler = \relative c'' {
  \repeat volta 2 {
    % Source page 1
    \tempo 4 = 104
    g4 d' c d4. \Tut e8 d e d c |
    \Son g'8 \Tut f \Son e \Tut d \Son c \Tut bfc \Son c4. \Tut d8 c d c bfc \bar "||"
    \NimSofyan \quarterBeams
    bfc4 \Son bfc8 c |
    d4~ d |
    e8 \Tut f e d |
    \Son e8. \Tut d16 cb8 d |
    cb8 d e16 f \Son
    \question "Source 2.2: “ri” is written between the last two sixteenths, could start on the D. The same in bars 16, 32 and 41, and for “de” in bar 48"
    { e16 \Tut d } |
    \Son d4~ d~ |
    d4 r |
  }
}

daglarTaslar = \relative c'' {
  \repeat volta 2 {
    \DevriHindiFour
    f4 f f8 \Tut e \Son f \Tut e f g g f e d |
    \Son g8 \Tut f \Son e \Tut d \Son c \Tut bfc \Son c \Tut bfc c d c d c bfc \bar "||"
    \NimSofyan \quarterBeams
    bfc4 \Son bfc8 c |
    d4~ d |
    e8 \Tut f e d |
    \Son e8. \Tut d16 cb8 d |
    cb8 d e16 f \Son e \Tut d |
    \Son d4~ d~ |
    d4 r |
  }
}

benimAhuzarima = \relative c'' {
  r4 bfc8 c |
  d4~ d |
  a4. \Tut e'8 |
  \Son e8 \Tut d c bfc |
  bfc8 a c \Son bfc16 \Tut a |
  \Son a4~ a~ |
  a4 r \bar "||"
}

dunGece = \relative c'' {
  \DevriHindiFour
  \question "Source 5.1: there is no opening repeat sign. The repeat after “taş idi” probably goes back to here"
  g4 d' c d4. \Tut e8 d e d c |
  \Son g'8 \Tut f \Son e \Tut d \Son c \Tut bfc \Son c4. \Tut d8 c d c bfc \bar "||"
  \NimSofyan \quarterBeams
  bfc4 \Son bfc8 c |
  d4~ d |
  e8 \Tut f e d |
  \Son e8. \Tut d16 cb8 d |
  cb8 d e16 f \Son e \Tut d |
  \Son d4~ d~ |
  d4 r \bar ":|.|:"
}

altimToprak = \relative c'' {
  \repeat volta 2 {
    \DevriHindiFour
    f4 f f8 \Tut e \Son f \Tut e f g g f e d |
    \Son g8 \Tut f \Son e \Tut d \Son c \Tut bfc \Son c \Tut bfc c d c d c bfc \bar "||"
    \NimSofyan \quarterBeams
    bfc4 \Son bfc8 c |
    d4~ d |
    e8 \Tut f e d |
    \Son e8. \Tut d16 cb8 d |
    cb8 d e16 f \Son e \Tut d |
    \Son d4~ d~ |
    d4 r |
  }
}

birYanaSen = \relative c'' {
  r4 bfc8 c |
  d4~ d |
  a4. \Tut e'8 |
  e8 d c bfc |
  \Son bfc8 \Tut a c \Son bfc16 \Tut a |
  \Son a4~ a~ |
  a4 r \bar "||"
}

BarlinesForm = {
  \repeat unfold 2 {
    % eyGaziler, dunGece
    \repeat unfold 2 { \DevriHindiFourBars }
    s2*7
    % daglarTaslar, altimToprak
    \repeat unfold 2 { \DevriHindiFourBars }
    s2*7
    % benimAhuzarima, birYanaSen
    s2*7
  }
}

TheBreaks = {
  % eyGaziler
  s4*7*2 \break
  s2*7 \break
  % daglarTaslar
  s4*7*2 \break
  s2*7 \break
  % benimAhuzarima
  s2*7 \break
  % dunGece
  s4*7*2 \break
  s2*7 \break
  % altimToprak
  s4*7*2 \break
  s2*7 \break
  % birYanaSen
  s2*7
}

MelodyForm = {
  \DevriHindiFour
  \key a \isfahan
  \eyGaziler \SectionBreak
  \daglarTaslar \SectionBreak
  \benimAhuzarima
  \dunGece \SectionBreak
  \altimToprak \SectionBreak
  \birYanaSen
}

LyricsOne={
  \new Lyrics \lyricsto "MelodyForm" {
    % eyGaziler
    Ey gâ -- zi -- ler __ yol gö -- rün -- dü __
    yi -- ne ga -- rip __ se -- ri -- me __
    % daglarTaslar
    dağ -- lar taş -- lar __ da -- ya -- na -- maz __
    be -- nim â -- hü __ zâ -- rı -- ma __
    % benimAhuzarima
    be -- nim â -- hü __ zâ -- rı -- ma __
    % dunGece
    Dün ge -- ce yâr __ ka -- pı -- sın -- da __
    yas -- tı -- ca -- ğım __ taş __ i -- di __
    % altimToprak
    al -- tım top -- rak __ üs -- tüm yap -- rak __
    yi -- ne gön -- lüm __ hoş __ i -- di __
    % birYanaSen
    bir ya -- na sen __ bir __ de ben __
  }
}

LyricsTwo={
  \new Lyrics \lyricsto "MelodyForm" {
    % eyGaziler
    \repeat unfold 15 { \skip 1 }
    % daglarTaslar
    u -- çan kuş -- lar __ da -- ya -- na --
    % The next line has words only in LyricsOne, so the extender doesn't go on there.
    \once \override LyricExtender.after-line-breaking =
    #(lambda (grob)
       (unless (unbroken-or-first-broken-spanner? grob)
         (ly:grob-suicide! grob)))
    maz __
    "" \repeat unfold 6 { \skip 1 }
    % benimAhuzarima
    \repeat unfold 7 { \skip 1 }
    % dunGece
    \repeat unfold 15 { \skip 1 }
    % altimToprak
    kal sa -- lık -- la __ kö -- mür göz -- lüm __
    bir ya -- na sen __ bir __ de ben __
  }
}

LyricsPrint = \markuplist {
  \vspace #0.5
  \line {
    \pad-to-box #'(0 . 51) #'(0 . 0)
    \column {
      "Ey gâziler yol göründü yine garip serime"
      "Dağlar taşlar dayanamaz benim âh ü zârıma"
      "Uçan kuşlar dayanamaz benim âh ü zârıma"
    }
    \column {
      "Dün gece yâr kapısında yastıcağım taş idi"
      "Altım toprak üstüm yaprak yine gönlüm hoş idi"
      "Kal salıkla kömür gözlüm bir yana sen birde ben"
    }
  }
}

usulcreate = {
  %\DevriHindiPattern
}

MelodyFormMidi = {}

UsulFormMidi = {}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\IsfahanText \SarkiText}
  titleLC = \markup {\IsfahanTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {(Ey gâziler yol göründü)}
  composername = \SultanSelimIII
  composerdate = \SultanSelimIIIDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \DevriHindiText}
  tempopiece = \markup {\NimSofyanText "(değişmeli)"}
  musicsource = \markup {"TRT Müzik Dairesi Yayınları, TSM Repertuar No: 4085"}
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 29, 2026"}
}

\paper {
  ragged-last-bottom = ##f %t is default
  system-system-spacing.padding = #1.4
  %system-system-spacing.basic-distance = #12 % default
  system-system-spacing.basic-distance = #14
  score-system-spacing =
  #'((basic-distance . 12)
     (minimum-distance . 6)
     (padding . 1)
     (stretchability . 12))%}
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
          \StaffOverrides \MelodyForm
        >>
        \LyricsOne \LyricsTwo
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

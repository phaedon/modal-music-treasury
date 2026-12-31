\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulbreak=\breakUsulOff
SectionBreak=\breakSectionOn
measures={}

% The source has no slurs, only ties. Between \tut and \son a syllable is held, so the
% notes take no words. \tut goes after the note that carries the syllable.
tut = \melisma
son = \melismaEnd

eyGaziler = \relative c'' {
  \repeat volta 2 {
    % Source page 1
    \tempo 4 = 104
    \bar ".|:"
    g4 d' c d4. \tut e8 d e d c |
    \son g'8 \tut f \son e \tut d \son c \tut bfc \son c4. \tut d8 c d c bfc |
    \NimSofyan \quarterBeams
    bfc4 \son bfc8 c |
    d4~ d |
    e8 \tut f e d |
    \son e8. \tut d16 cb8 d |
    cb8 d e16 f \son
    { e16 \tut d } |
    \son d4~ d~ |
    d4 r |
  }
}

daglarTaslar = \relative c'' {
  \repeat volta 2 {
    \DevriHindiFour
    f4 f f8 \tut e \son f \tut e f g g f e d |
    \son g8 \tut f \son e \tut d \son c \tut bfc \son c \tut bfc c d c d c bfc |
    \NimSofyan \quarterBeams
    bfc4 \son bfc8 c |
    d4~ d |
    e8 \tut f e d |
    \son e8. \tut d16 cb8 d |
    cb8 d e16 f \son e \tut d |
    \son d4~ d~ |
    d4 r |
  }
}

benimAhuzarima = \relative c'' {
  r4 bfc8 c |
  d4~ d |
  a4. \tut e'8 |
  \son e8 \tut d c bfc |
  bfc8 a c \son bfc16 \tut a |
  \son a4~ a~ |
  a4 r
  \bar ".|:-||"
}

dunGece = \relative c'' {
  \DevriHindiFour
  g4 d' c d4. \tut e8 d e d c |
  \son g'8 \tut f \son e \tut d \son c \tut bfc \son c4. \tut d8 c d c bfc |
  \NimSofyan \quarterBeams
  bfc4 \son bfc8 c |
  d4~ d |
  e8 \tut f e d |
  \son e8. \tut d16 cb8 d |
  cb8 d e16 f \son e \tut d |
  \son d4~ d~ |
  d4 r \bar ":|.|:"
}

altimToprak = \relative c'' {
  \repeat volta 2 {
    \DevriHindiFour
    f4 f f8 \tut e \son f \tut e f g g f e d |
    \son g8 \tut f \son e \tut d \son c \tut bfc \son c \tut bfc c d c d c bfc |
    \NimSofyan \quarterBeams
    bfc4 \son bfc8 c |
    d4~ d |
    e8 \tut f e d |
    \son e8. \tut d16 cb8 d |
    cb8 d e16 f \son e \tut d |
    \son d4~ d~ |
    d4 r |
  }
}

birYanaSen = \relative c'' {
  r4 bfc8 c |
  d4~ d |
  a4. \tut e'8 |
  e8 d c bfc |
  \son bfc8 \tut a c \son bfc16 \tut a |
  \son a4~ a~ |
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

lyricsOne={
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

lyricsTwo={
  \new Lyrics \lyricsto "MelodyForm" {
    % eyGaziler
    \repeat unfold 15 { \skip 1 }
    % daglarTaslar
    u -- çan kuş -- lar __ da -- ya -- na --
    % The next line has words only in lyricsOne, so the extender doesn't go on there.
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
  system-system-spacing.padding = #1.4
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
        \lyricsOne \lyricsTwo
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

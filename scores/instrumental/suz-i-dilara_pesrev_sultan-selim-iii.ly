\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn

sectionOne = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "31.1"
    \question "Source 31.1: this section has a closing repeat but no opening sign. Does it repeat from here?"
    \question "Source 31.1: no usul is named, so none is printed. A published version is said to give Ağır Düyek. Should it be added?"
    g8 fk g a g4 a8 b |
    a8 fk g4 b8 c b4 |
    c8 d c4 d8 e d4 |
    \tuplet 3/2 { g8 f e } \tuplet 3/2 { d8 c b } a4 e'8 d |
    e4 f8 g f e4 f8 |
    \sourceStaff "31.2" e8
    \question "Source 31.2: the mark like “<” over syncopated notes was read as an accent, here and everywhere else. Is that right?"
    d4-> e8 d c4-> d8 |
    c4 b \slashedGrace e8 d8 c d e |
    d4 e a, e'8( d) |
    e4 f8 g f e4 f8 |
    \question "Source 31.2: a blot partly covers these beams. Are the notes right?"
    { f16( e d c) } d4 e8( fk) g(
    \question "Source 31.2: a blot partly covers the stem of this A. Is the note right?"
    a) |
    \sourceStaff "31.3" f8( g) e( f) d( f) e-. d-. |
    c8 b a g a4 e'8( d) |
    e4 f8 g f e4-> f8 |
    e8 d c4 d8( f) e-. d-. |
    c8( e) d-. c-. b d c b |
    \sourceStaff "31.4" a8( c) b-. a-. \slashedGrace a8 g8 fk g a |
    g4 a8 bfk
    \question "Source 31.4: C has no sharp, unlike the similar bars later. Is that right?"
    c d4 c8 |
    bfk8( a) g-. bfk-. a g fk g |
    fk8 g a b g r c4 |
    b8( c) a( b) g( a) fk( g) |
  }
  \alternative {
    { \sourceStaff "31.5" e8 fk d4 g8 r a4 | }
    { a16 g fk g a4 \slashedGrace a8 g8 a g fk | }
  }
}

sectionTwo = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "31.5" g8 r a2~ a4 |
    bfk2~ bfk8 a
    \question "Source 31.5: the first B flat was taken to last through the bar. Is this B flat too?"
    bfk-. c-. |
    \slashedGrace c8
    \question "Source 31.5: B is natural here, but the published version is said to have B flat. Which is right?"
    b8( a) g-. a-. g b a g |
    \sourceStaff "31.6" f8 e d c d4 a'8 g |
    a4
    \question "Source 31.6: B is natural here, but the published version is said to have B flat. Which is right?"
    b c8( d) b-. c-. |
    d2 c4 d8 c |
    bfk4 \slashedGrace d8 c8
    \question "Source 31.6: the first B flat was taken to last through the bar. Is this B flat too?"
    bfk a4 bfk8 a |
    g4 fk g2 |
    a8 bfk a bfk cb d4-> cb8 |
    bfk8 a g4 a8 r c r |
    \sourceStaff "31.7" b8( c) a-. b-. g( a) fk-. g-. |
    e8 fk d2 a'8 bfk |
    a4 bfk cb8( d) bfk-. cb-. |
    d2 e8(
    \question "Source 31.7: F has no sign in this bar. Written as F sharp, from his key signature, but similar passages have F natural. Which is right?"
    fk) e-. d-. |
    c8( bfk) c-. d-. e(
    \question "Source 31.7: F has no sign in this bar. Written as F sharp, from his key signature, but similar passages have F natural. Which is right?"
    fk) e-. d-. |
    cb8 bfk a2 e'8 d |
    e4
    \question "Source 31.7: F has no sign in this bar. Written as F sharp, from his key signature, but similar passages have F natural. Which is right?"
    fk8 g fk e4-> fk8 |
    \sourceStaff "31.8" e8( d) c4-. d8( f) e-. d-. |
    c8( e) d-. c-. b( d) c-. b-. |
    a8( c) b-. a-. \slashedGrace a8 g8( fk) g-. a-. |
    g4 a8 bfk cb d4-> cb8 |
    bfk8( a) g-. bfk-. a( g) fk-. g-. |
  }
  \alternative {
    { fk8 g a b g r a r | }
    {
      \sourceStaff "31.9" fk8 g a b g r a r \bar "||"
      % Half a bar in the source, leading into the next section
      \set Timing.measureLength = #1/2
      \question "Source 31.9: an extra half bar after the second ending. Kept as written. Is that right?"
      { g8[ g' fk a] } |
    }
  }
}

sectionThree = \relative c'' {
  \set Timing.measureLength = #1
  \repeat volta 2 {
    \sourceStaff "31.9" g'2 fk |
    g8( fk) g-. a-. g( a) g-. fk-. |
    e8 f e d e4 fk |
    g8 a g fk g4 a~ |
    a4 fk8 g fk4 g |
    \sourceStaff "31.10" a2 bfk |
    bfk8 a bfk c bfk a g a |
    g8 bfk a g f e d cb |
    % Three beats in the source
    \set Timing.measureLength = #3/4
    \question "Source 31.10: this bar has only three beats in the source. The notes are legible, with no obvious correction. What is missing?"
    { d4 a'8 g bfk c } |
    \set Timing.measureLength = #1
    bfk8 a4-> bfk8 a g4-> a8 |
    g8 f4 g8 f4 e |
    \sourceStaff "31.11" f8 e f g f a g4 |
    r4 e8
    \question "Source 31.11: a stain touches this bar. Are the notes right?"
    f e4 f |
    g2 a |
    g4 a8 g f4 g8 f |
    e8( f) e( g) f2 |
    r4
    \question "Source 31.11: F has no sign in this bar. Written as F sharp, from his key signature, but similar passages have F natural. Which is right?"
    fk8 e fk4 a8 g |
    g8 a g
    \question "Source 31.11: F has no sign in this bar. Written as F sharp, from his key signature, but similar passages have F natural. Which is right?"
    fk fk g fk e |
    % Three beats in the source
    \set Timing.measureLength = #3/4
    \sourceStaff "31.12" \tuplet 3/2 {
      \question "Source 31.12: this bar has only three beats in the source. The notes are legible, with no obvious correction. What is missing?"
      e16([
      \question "Source 31.12: the natural sign at the start of the bar is at the height of E. Read as F natural. Is that right?"
      f e)
    } d8-.] \slashedGrace f8 g4~ g8.
    \question "Source 31.12: a stain touches the end of this bar. Are the notes right?"
    f16 |
    \set Timing.measureLength = #1
    efk8 d c b \slashedGrace d8 c8[ b] c[ d] |
    c8 e d4 r b8 c |
    b4 c d2 |
    e2 f8 a g f |
    e8 g f
    \question "Source 31.12: a dot after this E was read as a speck. Is that right?"
    e d f e d |
    \sourceStaff "32.1" c8 b a g a4 e'8 d |
    e4 f8 g f e4 f8 |
    e8 d c4 d8( f) e-. d-. |
    c8( e) d-. c-. b( d) c-. b-. |
    a8( c) b-. a-. \slashedGrace a8 g8 fk g a |
    \sourceStaff "32.2" g4 a8 bfk cb d4 cb8 |
    bfk8.[ a16] g8[ bfk] a g fk g |
  }
  \alternative {
    { fk8 g a b g g' fk a | }
    {
      \question "Source 32.2: this second ending, bars 80 and 81, starts by repeating the bar before the endings. Kept as written. Is that right?"
      bfk,8.[ a16] g8[ bfk] a g fk g |
      g4 r g c8 b |
    }
  }
}

sectionFour = \relative c'' {
  \bar ".|:-||"
  \sourceStaff "32.3"
  \question "Source 32.3: the repeat that opens here never closes. Where should it close?"
  c4 dfk c2 |
  \question "Source 32.3: B has no sign in bars 82–90. Written as B koma flat, after a published version. Is that right?"
  bfc2 c8 dfk e f |
  e8 dfk c dfk c bfc a bfc |
  c8 dfk c bfc a bfc c4 |
  r4 a8 g a4 bfc |
  c8 dfk bfc c dfk2 |
  e8 g f e dfk c bfc dfk |
  \sourceStaff "32.4" c8 bfc c dfk c4 d8 e |
  d8 c bfc c bfc4 c |
  d8 e cb d e2 |
  d8( f) e-. d-. c( e) d-. c-. |
  b8 d c b a b g4 |
  a8( b) c-. d-. b( c) a( b) |
  \sourceStaff "32.5" g8 a fk g e fk d4 |
  e4~ e8[ fk] e[ fk] d4 |
  r4 e8 fk g4 fk |
  g8( a) fk( g) a( b) g( a) |
  b8( c) a( b) c( d) b( c) |
  \sourceStaff "32.6" d8( e) cb( d) \tuplet 3/2 { e8([ f e)] } \tuplet 3/2 {
    d8[
    \question "Source 32.6: the C sharp was carried to this second triplet. Should this be C natural?"
    cb b]
  } |
  a4 e'8 d e4 f8 g |
  f8 e4-> f8 f16( e d cb) d4 |
  e8( fk) g( a) fk( g) e(
  \question "Source 32.6: the first two F's of the bar are sharp and the last is natural, as on the page. Is that right?"
  f) |
  d8
  \question "Source 32.6: F has no sign in this bar. Written as F sharp, from his key signature, but similar passages have F natural. Which is right?"
  fk e d c[ b] e16([ d c b)] |
  \sourceStaff "32.7" a4 e'8 d e4 f8 g |
  f8 e4-> f8 e4 d8 c |
  d8( f) e-. d-. b( d) c-. b-. |
  a8( c) b-. a-. g( fk) g-. a-. |
  g4 a8 bfk cb d4-> cb8 |
  \sourceStaff "32.8" bfk8.[ a16] g8[ bfk] a g fk g |
  fk8 g a b g4 r-\tweak self-alignment-X #RIGHT _\markup \italic "D.C." |
  \textEndMark \markup \musicglyph "scripts.ufermata"
  \tweak direction #DOWN \textEndMark \markup \musicglyph "scripts.dfermata"
  \bar "||"
}

barlinesForm = { }

breaksForm = {
  % sectionOne
  \repeat unfold 4 { s1*4 \break }
  \repeat unfold 2 { s1*3 \break }
  % sectionTwo
  \repeat unfold 5 { s1*4 \break }
  s1*4 s2 \break
  % sectionThree
  s1*4 \break
  s1*4 \break
  s2. s1*3 \break
  s1*4 \break
  s1*2 s2. s1 \break
  s1*4 \break
  s1*4 \break
  s1*3 \break
  s1*3 \break
  % sectionFour
  \repeat unfold 6 { s1*4 \break }
  \repeat unfold 2 { s1*3 \break }
}

melodyForm = {
  \time 4/4
  \key g \suzidilara
  \sectionOne \sectionBreak
  \sectionTwo \sectionBreak
  \sectionThree \sectionBreak
  \sectionFour
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\SuzidilaraText \PesrevText}
  titleLC = \markup {\SuzidilaraTextLC \PesrevTextLC}
  formUC = \PesrevText
  formLC = \PesrevTextLC
  subtitleText = \markup {"(Σουζτιλαράκη. Πιστρέφη.)"}
  composername = \SultanSelimIII
  composerdate = \SultanSelimIIIDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {""}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book I, pp. 31–32"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 26, 2026"}
}

\paper {
  system-system-spacing.basic-distance = #12
  max-systems-per-page = 10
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
    }
  }
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

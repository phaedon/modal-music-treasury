\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

% The source has six sections without names
sectionOne = \relative c' {
  \sourceStaff "24.1"
  \question "Source 24.1: this is the first of six sections without names, from bars 1, 29, 43, 73, 90 and 132. Which hâne is it, or is it the teslim?"
  g'8 r d' efb16( fb) | efb8 d16( efb) d8 c | d16( c) bfc( c) bfc( c) a8 | r8 bfc16( c) bfc( c) a8 |
  bfc16( c bfc c) d( efb d c) | d16( c bfc c) bfc8 g | \sourceStaff "24.2" a16( bfc a g) a8 bfc16( c) | bfc16( a) g8 d' efb16( fb) |
  efb8 d16( efb) d8 c | d16( c bfc c) bfc8 c | d8. efb16 fb8 g16( a) | g16( fb efb fb) efb( d c d) |
  \sourceStaff "24.3" c8 d4 bfc8 | c16( d c bfc) c8 d | d8 r g4 | fb8 g16( a) g8 fb |
  efb16( fb d efb) c( d) bfc8-. | c8. d16 efb8 fb | d8 efb c d16( efb) | d16( c) bfc8 r d16(
  \question "Source 24.3: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e) |
  \sourceStaff "24.4" d8 c16( bfc) a8 bfc | g8. d'16
  \question "Source 24.4: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e8 d16( c) | d16( c bfc c) bfc8 g | a16( bfc a g) a8 bfc16( c) |
  bfc16( a) g8~ g \tuplet 3/2 { a16( g a) } | g8. c16 bfc8 c | d16(
  \question "Source 24.4: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e f g) e( f d e) | \sourceStaff "24.5" c16 d bfc c a8 bfc |
}

sectionTwo = \relative c' {
  \sourceStaff "24.5"
  \question "Source 24.5: this is the second of six sections without names, from bars 1, 29, 43, 73, 90 and 132. Which hâne is it, or is it the teslim?"
  g'8 r d' efb16( fb) | efb8 d16( efb) d8 cb | d16( cb) bfc8
  \question "Source 24.5: the C sharp was carried to this later C. Is it sharp too?"
  cb d | r8 fb4 efb8 |
  fb8 d efb16 d cb d | cb8 d4
  \question "Source 24.5: the small sign over this C was read as a natural. Is that right?"
  c8 | \sourceStaff "24.6" c16( d c bfc) c8 d | d8 r a'4 |
  g8. a16
  \question "Source 24.6: the size of this B flat is uncertain. Written as küçük mücenneb. Is that right?"
  bfk( c bfk a) | a16( g) g( fb) efb( d) c8-. | d8. efb16 fb8 g16( a) | g16( fb efb fb) efb( d c d) |
  c8 d4 bfc8 | \sourceStaff "24.7" c16( d c bfc) c8 d |
}

sectionThree = \relative c'' {
  \sourceStaff "24.7"
  \question "Source 24.7: this is the third of six sections without names, from bars 1, 29, 43, 73, 90 and 132. Which hâne is it, or is it the teslim?"
  d8. efb16 d8 c | d8 efb16( fb) efb8 fb16( g) | fb16( efb d efb) d8 c | d16( c bfc c) bfc( ab) bfc8 |
  bfc8 c16( d) c8 bfc | c8 d
  \question "Source 24.7: this grace note is E natural, but the matching bar 109 has E flat. There is also an unexplained dot below it. Which is right?"
  \slashedGrace e8 d16( cb) d8 | \sourceStaff "24.8" g,8. a16 bfc8 c | d8
  \question "Source 24.8: the mark over this long note was read as an accent. Is that right?"
  efb4-> d8 |
  d8 cb16( d) cb8 d | efb8 d a' g16( fb) | fb16 efb d8 r \tuplet 3/2 { efb16( d efb) } | d8. bfc16 c( d c bfc) |
  d8. efb16 fb8 g | fb8[ a] g r | \sourceStaff "24.9"
  \question "Source 24.9: the matching passage has one more bar before this one, bar 118. Without it, this section is one bar short of 28. Is a bar missing?"
  fb8 g16( a) g8 fb | efb8 d16( efb) d( c) bfc8 |
  c8. d16 efb8 fb | d8 efb c d16( efb) | d16( c) bfc8 r d16(
  \question "Source 24.9: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e) | d8 c16( bfc) a8 bfc |
  g8. d'16
  \question "Source 24.9: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e8 d16( c) | \sourceStaff "24.10" d16( c bfc c) bfc8 g | a16( bfc a g) d'8 c16( bfc) | bfc16( a) g4 \tuplet 3/2 { a16( g a) } |
}

sectionThreeFirstEnding = \relative c' {
  \sourceStaff "24.10" g'8. c16 bfc8 c | d16(
  \question "Source 24.10: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e f g) e( f) d( e) | c16( d) bfc( c) a8( bfc) |
}

sectionThreeSecondEnding = \relative c' {
  \sourceStaff "24.11" g'8. g'16
  \question "Source 24.11: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e( fb g a) | fb8 g4. | g32( fb g a) g16 fb efb( d) c8 |
}

sectionFour = \relative c'' {
  \sourceStaff "24.11"
  \question "Source 24.11: this is the fourth of six sections without names, from bars 1, 29, 43, 73, 90 and 132. Which hâne is it, or is it the teslim?"
  g'4 fb | a16( g fb g) fb( g a
  \question "Source 24.11: the size of this B flat is uncertain. Written as küçük mücenneb. Is that right?"
  bfk) | g8 a4. | r8 g4 c8 |
  \sourceStaff "24.12" a8
  \question "Source 24.12: the size of this B flat is uncertain. Written as küçük mücenneb. Is that right?"
  bfk16( a) g8 a16( g) | fb8 g16( fb) efb8 fb16( efb) | d8 efb16 d c4 | fb16( g) fb( g) a8 g |
  a16( g)
  \question "Source 24.12: the mark over this long note was read as an accent. Is that right?"
  fb4-> d8 | efb8( d) a' g16( fb) | fb16 efb
  \question "Source 24.12: the mark over this long note was read as an accent. Is that right?"
  d4-> \tuplet 3/2 { efb16( d efb) } |
}

sectionFourFirstEnding = \relative c'' {
  \sourceStaff "25.1"
  \question "Source 25.1: the dot on this note is misplaced in the source. Written as a dotted eighth. Is that right?"
  d8. g16 fb8 g | a8
  \question "Source 25.1: the size of this B flat is uncertain. Written as küçük mücenneb. Is that right?"
  bfk16 c bfk8 a |
  \question "Source 25.1: the size of this B flat is uncertain. Written as küçük mücenneb. Is that right?"
  bfk16 a g fb efb d c8 |
}

sectionFourSecondEnding = \relative c'' {
  \sourceStaff "25.1" d8. bfc16 c( d c bfc) | d8. f16
  \question "Source 25.1: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e8 d | c16 d c bfc a8 bfc |
}

sectionFive = \relative c' {
  \sourceStaff "25.1"
  \question "Source 25.1: a repeat opens here and never closes. Should the section repeat?"
  \question "Source 25.1: this is the fifth of six sections without names, from bars 1, 29, 43, 73, 90 and 132. Which hâne is it, or is it the teslim?"
  g'4 d'8 efb16( fb) | \sourceStaff "25.2" efb16( fb) d4. | d16( cb)
  \question "Source 25.2: there is an extra sharp before this B. Written as B koma flat. Is that right?"
  bfc8
  \question "Source 25.2: the C sharp was carried to this later C. Is it sharp too?"
  cb d | r8 fb4 d8 |
  fb8 d efb16( d cb d) | cb8 d4 bfc8 | c16( d c bfc) d8 cb | d8 r a'4 |
  g8. a16
  \question "Source 25.2: the size of this B flat is uncertain. Written as küçük mücenneb. Is that right?"
  bfk8 a | g8 fb efb16( d) c8-. | \sourceStaff "25.3"
  \question "Source 25.3: the dot on this note is missing in the source. Written as a dotted eighth. Is that right?"
  d8. efb16 fb8 g | fb8 efb16( fb) efb( d cb d) |
  cb8 d4 bfc8 | c16( d c bfc) d8 r | d8. efb16 d8 c | d8 efb16( fb) efb8 fb16( g) |
  fb16( efb) d4 bfc8 | d16( c bfc c) bfc8 r | \sourceStaff "25.4" bfc8 c16( d) c8 bfc | c8 d \slashedGrace efb8( d16) cb d8 |
  g,8. a16 bfc8 c | d8
  \question "Source 25.4: the mark over this long note was read as an accent. Is that right?"
  efb4-> d8 | d8
  \question "Source 25.4: the mark over this long note was read as an accent. Is that right?"
  cb4-> d8 | efb8 d a' g16( fb) |
  fb16( efb) d4 \tuplet 3/2 { efb16( d efb) } | \sourceStaff "25.5" d8. bfc16 c( d c bfc) | d8. efb16 fb8 g | fb8[ a g] r |
  d8 r g4 | fb8 g16( a) g8 fb | efb8 d d16( c) bfc8-. | c8. d16 efb8 fb |
  \sourceStaff "25.6" d8 efb c d16( efb) | d16( c) bfc4 d16(
  \question "Source 25.6: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e) | d8 c16( bfc) a8 bfc | g8. c16 d8 c |
  d16( c) bfc4 g8 | a16( bfc a g) a8 bfc16( c) | bfc16( a) g4 \tuplet 3/2 { a16( g a) } | \sourceStaff "25.7" g8.
  \question "Source 25.7: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e16 f g f e |
  g8.
  \question "Source 25.7: the size of this B flat is uncertain. Written as küçük mücenneb. Is that right?"
  bfk16 a8 g | f8[
  \question "Source 25.7: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e d] r |
}

sectionSix = \relative c' {
  \sourceStaff "25.7"
  \question "Source 25.7: this is the sixth of six sections without names, from bars 1, 29, 43, 73, 90 and 132. Which hâne is it, or is it the teslim?"
  g'4 g8
  \question "Source 25.7: A flat in bars 132–145 is written as bakiye, as in hicaz on G. Is that right?"
  afb16( bfc) | afb8 g4 fb8 | g8 afb bfc afb16( bfc) | afb8 g4. |
  g16 fb
  \question "Source 25.7: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e8 fb g | \sourceStaff "25.8" fb8 g4 fb8 | g8 afb4 g8 | r8 c4 bfc8 |
  bfc16( afb) g8-. afb bfc | c8[ bfc c d] | d16( c) bfc4. | bfc16( afb) g8 bfc c |
  d8
  \question "Source 25.8: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e16 f e8 d | \sourceStaff "25.9" c16( d c bfc) bfc afb g8 | bfc4 c | d8. efb16 d8 c |
  d8 efb fb efb | fb16( efb) d8-. r
  \question "Source 25.9: this note has a crossed flag. Written as an eighth, to fill the bar. Is that right?"
  efb | efb16( d) c8 r
  \question "Source 25.9: this note has a crossed flag. Written as an eighth, to fill the bar. Is that right?"
  d | d16( c) bfc8 r d16(
  \question "Source 25.9: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e) |
  \sourceStaff "25.10" d8 c16( bfc) a8 bfc | g8. c16 d8 c | \tuplet 3/2 {
    \question "Source 25.10: E is written as natural, because the bar has no flat before it. Was the flat left out?"
    e16( d c)
  } bfc4 g8 | a8. g16 d'8 c16( bfc) |
  bfc16( a) g4 \tuplet 3/2 { a16( g a) } | g8.
  \question "Source 25.10: E is written as natural, because the bar has no flat before it. Was the flat left out?"
  e16 f g f e |
}

sectionSixFirstEnding = \relative c' {
  \sourceStaff "25.10" g'8.
  \question "Source 25.10: this B has no flat, unlike the similar bar 130. Written as B koma flat. Is that right?"
  bfc16 a8 g |
}

sectionSixSecondEnding = \relative c' {
  \sourceStaff "25.11" g'4. \tuplet 3/2 { a16( g a) } | g4 r |
}

barlinesForm = { }

breaksForm = {
  % Sections 1 and 2
  \repeat unfold 6 { s2*7 \break }
  % Section 3 and its first ending
  \repeat unfold 3 { s2*7 \break }
  s2*6 \break
  % Its second ending, and section 4
  \repeat unfold 2 { s2*7 \break }
  s2*6 \break
  % Section 5
  \repeat unfold 5 { s2*7 \break }
  s2*7 \pageBreak
  % Section 6
  \repeat unfold 3 { s2*7 \break }
}

melodyForm = {
  \NimSofyan \quarterBeams
  \key g \suznak
  \repeat volta 2 { \sectionOne }
  \repeat volta 2 { \sectionTwo }
  \repeat volta 2 { \sectionThree }
  \alternative {
    { \sectionThreeFirstEnding }
    { \sectionThreeSecondEnding }
  }
  \repeat volta 2 { \sectionFour }
  \alternative {
    { \sectionFourFirstEnding }
    { \sectionFourSecondEnding }
  }
  % The source opens a repeat here and never closes it
  \bar ".|:-||"
  \sectionFive
  \repeat volta 2 { \sectionSix }
  \alternative {
    { \sectionSixFirstEnding }
    { \sectionSixSecondEnding }
  }
  \bar "|."
}

usulCreate = { }

melodyFormMidi = { }

usulFormMidi = { }

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\SuznakText \PesrevText}
  titleLC = \markup {\SuznakTextLC \PesrevTextLC}
  formUC = \PesrevText
  formLC = \PesrevTextLC
  subtitleText = \markup {"(Πιστρέφη Σουζινάκη)"}
  composername = \TanburiEminAga
  composerdate = \TanburiEminAgaDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  % The source doesn't name the usul
  usulname = \markup {\UsuluText \DevriKebirText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book I, pp. 24–25"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 26, 2026"}
}

\paper {
  ragged-last-bottom = ##t
  markup-system-spacing.padding = #2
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
    >>
    \layout {
    }
  }
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

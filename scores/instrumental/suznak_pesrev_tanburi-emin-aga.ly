\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

% The source has six sections without names
sectionOne = \relative c' {
  \sourceStaff "24.1" g'8 r d' efb16( fb) | efb8 d16( efb) d8 c | d16( c) bfc( c) bfc( c) a8 | r8 bfc16( c) bfc( c) a8 |
  bfc16( c bfc c) d( efb d c) | d16( c bfc c) bfc8 g | \sourceStaff "24.2" a16( bfc a g) a8 bfc16( c) | bfc16( a) g8 d' efb16( fb) |
  efb8 d16( efb) d8 c | d16( c bfc c) bfc8 c | d8. efb16 fb8 g16( a) | g16( fb efb fb) efb( d c d) |
  \sourceStaff "24.3" c8 d4 bfc8 | c16( d c bfc) c8 d | d8 r g4 | fb8 g16( a) g8 fb |
  efb16( fb d efb) c( d) bfc8-. | c8. d16 efb8 fb | d8 efb c d16( efb) | d16( c) bfc8 r d16( e) |
  \sourceStaff "24.4" d8 c16( bfc) a8 bfc | g8. d'16 e8 d16( c) | d16( c bfc c) bfc8 g | a16( bfc a g) a8 bfc16( c) |
  bfc16( a) g8~ g \tuplet 3/2 { a16( g a) } | g8. c16 bfc8 c | d16( e f g) e( f d e) | \sourceStaff "24.5" c16 d bfc c a8 bfc |
}

sectionTwo = \relative c' {
  \sourceStaff "24.5" g'8 r d' efb16( fb) | efb8 d16( efb) d8 cb | d16( cb) bfc8 cb d | r8 fb4 efb8 |
  fb8 d efb16 d cb d | cb8 d4 c8 | \sourceStaff "24.6" c16( d c bfc) c8 d | d8 r a'4 |
  g8. a16 bfk( c bfk a) | a16( g) g( fb) efb( d) c8-. | d8. efb16 fb8 g16( a) | g16( fb efb fb) efb( d c d) |
  c8 d4 bfc8 | \sourceStaff "24.7" c16( d c bfc) c8 d |
}

sectionThree = \relative c'' {
  \sourceStaff "24.7" d8. efb16 d8 c | d8 efb16( fb) efb8 fb16( g) | fb16( efb d efb) d8 c | d16( c bfc c) bfc( ab) bfc8 |
  bfc8 c16( d) c8 bfc | c8 d \slashedGrace e8 d16( cb) d8 | \sourceStaff "24.8" g,8. a16 bfc8 c | d8 efb4-> d8 |
  d8 cb16( d) cb8 d | efb8 d a' g16( fb) | fb16 efb d8 r \tuplet 3/2 { efb16( d efb) } | d8. bfc16 c( d c bfc) |
  d8. efb16 fb8 g | fb8[ a] g r | \sourceStaff "24.9" fb8 g16( a) g8 fb | efb8 d16( efb) d( c) bfc8 |
  c8. d16 efb8 fb | d8 efb c d16( efb) | d16( c) bfc8 r d16( e) | d8 c16( bfc) a8 bfc |
  g8. d'16 e8 d16( c) | \sourceStaff "24.10" d16( c bfc c) bfc8 g | a16( bfc a g) d'8 c16( bfc) | bfc16( a) g4 \tuplet 3/2 { a16( g a) } |
}

sectionThreeFirstEnding = \relative c' {
  \sourceStaff "24.10" g'8. c16 bfc8 c | d16( e f g) e( f) d( e) | c16( d) bfc( c) a8( bfc) |
}

sectionThreeSecondEnding = \relative c' {
  \sourceStaff "24.11" g'8. g'16 e( fb g a) | fb8 g4. | g32( fb g a) g16 fb efb( d) c8 |
}

sectionFour = \relative c'' {
  \sourceStaff "24.11" g'4 fb | a16( g fb g) fb( g a bfk) | g8 a4. | r8 g4 c8 |
  \sourceStaff "24.12" a8 bfk16( a) g8 a16( g) | fb8 g16( fb) efb8 fb16( efb) | d8 efb16 d c4 | fb16( g) fb( g) a8 g |
  a16( g) fb4-> d8 | efb8( d) a' g16( fb) | fb16 efb d4-> \tuplet 3/2 { efb16( d efb) } |
}

sectionFourFirstEnding = \relative c'' {
  \sourceStaff "25.1" d8. g16 fb8 g | a8 bfk16 c bfk8 a | bfk16 a g fb efb d c8 |
}

sectionFourSecondEnding = \relative c'' {
  \sourceStaff "25.1" d8. bfc16 c( d c bfc) | d8. f16 e8 d | c16 d c bfc a8 bfc |
}

sectionFive = \relative c' {
  \sourceStaff "25.1" g'4 d'8 efb16( fb) | \sourceStaff "25.2" efb16( fb) d4. | d16( cb) bfc8 cb d | r8 fb4 d8 |
  fb8 d efb16( d cb d) | cb8 d4 bfc8 | c16( d c bfc) d8 cb | d8 r a'4 |
  g8. a16 bfk8 a | g8 fb efb16( d) c8-. | \sourceStaff "25.3" d8. efb16 fb8 g | fb8 efb16( fb) efb( d cb d) |
  cb8 d4 bfc8 | c16( d c bfc) d8 r | d8. efb16 d8 c | d8 efb16( fb) efb8 fb16( g) |
  fb16( efb) d4 bfc8 | d16( c bfc c) bfc8 r | \sourceStaff "25.4" bfc8 c16( d) c8 bfc | c8 d \slashedGrace efb8( d16) cb d8 |
  g,8. a16 bfc8 c | d8 efb4-> d8 | d8 cb4-> d8 | efb8 d a' g16( fb) |
  fb16( efb) d4 \tuplet 3/2 { efb16( d efb) } | \sourceStaff "25.5" d8. bfc16 c( d c bfc) | d8. efb16 fb8 g | fb8[ a g] r |
  d8 r g4 | fb8 g16( a) g8 fb | efb8 d d16( c) bfc8-. | c8. d16 efb8 fb |
  \sourceStaff "25.6" d8 efb c d16( efb) | d16( c) bfc4 d16( e) | d8 c16( bfc) a8 bfc | g8. c16 d8 c |
  d16( c) bfc4 g8 | a16( bfc a g) a8 bfc16( c) | bfc16( a) g4 \tuplet 3/2 { a16( g a) } | \sourceStaff "25.7" g8. e16 f g f e |
  g8. bfk16 a8 g | f8[ e d] r |
}

sectionSix = \relative c' {
  \sourceStaff "25.7" g'4 g8 afb16( bfc) | afb8 g4 fb8 | g8 afb bfc afb16( bfc) | afb8 g4. |
  g16 fb e8 fb g | \sourceStaff "25.8" fb8 g4 fb8 | g8 afb4 g8 | r8 c4 bfc8 |
  bfc16( afb) g8-. afb bfc | c8[ bfc c d] | d16( c) bfc4. | bfc16( afb) g8 bfc c |
  d8 e16 f e8 d | \sourceStaff "25.9" c16( d c bfc) bfc afb g8 | bfc4 c | d8. efb16 d8 c |
  d8 efb fb efb | fb16( efb) d8-. r efb | efb16( d) c8 r d | d16( c) bfc8 r d16( e) |
  \sourceStaff "25.10" d8 c16( bfc) a8 bfc | g8. c16 d8 c | \tuplet 3/2 { e16( d c) } bfc4 g8 | a8. g16 d'8 c16( bfc) |
  bfc16( a) g4 \tuplet 3/2 { a16( g a) } | g8. e16 f g f e |
}

sectionSixFirstEnding = \relative c' {
  \sourceStaff "25.10" g'8. bfc16 a8 g |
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

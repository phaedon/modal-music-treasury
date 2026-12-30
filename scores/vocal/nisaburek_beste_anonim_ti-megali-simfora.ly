\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

% Transcribed from Byzantine notation. One beat of the source is a quarter note, and the
% tonic is written at its own place, on A (dügâh).

stichosOne = \relative e'' {
  % Source page 1
  e2( e8 db4) e8 |
  fc8( e fc e) e( d d cb) |
  cb2 e8( d d cb) |
  cb8( bfb bfb a a2) |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4) a8( b) |
  cb4( b8 a) a2 |

  e'2( e8 db4) e8 |
  fc8( e fc e) e( d d cb) |
  cb2 e8( d d cb) |
  cb8( bfb bfb a a2) |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4) a8( b) |
  cb4( b8 a) a2 |

  a'4( a a) e |
  fk8( e fk4) d( g8 fk) |
  fk8( e e d cb b a) b |
  cb8( d cb b~ b2) |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  % Source page 2
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4 a8) b |
  cb4( b8 a) a2 |
}

terennumOne = \relative e'' {
  e2 e8( db e fk) |
  g4~( g8 fk e d cb4) |
  cb4 a b cb |
  \Triplet { d8( cb d } e8 d cb b a4) |
  e'8( cb d b) cb( a b gb) |
  a4 e'8( db) e4 r |
  e8( db e a,) e'( db e fk) |
  g4~( g8 fk e d cb4) |
  cb4 a b cb |
  \Triplet { d8( cb d } e8 d cb b a4) |
  e'8( cb d b) cb( a b gb) |
  a2. r4 |
}

stichosTwo = \relative e'' {
  e2( e8 db4) e8 |
  fc8( e fc e) e( d d cb) |
  cb2 e8( d d cb) |
  cb8( bfb bfb a a2) |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4 a8) b |
  cb4( b8 a) a2 |

  e'2( e8 db db) e |
  fc8( e fc e) e( d d cb) |
  cb2 e8( d d cb) |
  cb8( bfb bfb a~ a4) r |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4 a8) b |
  cb4( b8 a) a2 |

  a'4( a a)
  % Source page 3
  e4 |
  fk8( e fk4) d( g8 fk) |
  fk8( e e d cb b a) b |
  cb8( d cb b~ b2) |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4 a8) b |
  cb4( b8 cb) a2 |
}

terennumTwo = \relative e'' {
  e2 e8( db e fk) |
  g4~( g8 fk e d cb4) |
  cb4 a b cb |
  \Triplet { d8( cb d } e8 d cb b a4) |
  e'8( cb d b) cb( a b gb) |
  a4 e'8( db) e2 |
  e8( db e a,) e'( d e fk) |
  g4~( g8 fk e d cb4) |
  cb4 a b cb |
  \Triplet { d8( cb d } e8 d cb b a4) |
  e'8( cb d b) cb( a b gb) |
  a2. r4 |
}

stichosThree = \relative a' {
  a2( cb8 d cb) d |
  e8( fk g fk) fk( e e d) |
  d8( cb cb b) d( cb b a) |
  b8( cb b a~ a4) r |
  d2( cb8 b a) a |
  b4( cc8 b a gb fc) fc |
  b8( a a gb gb e fc) e |
  gb4( fc8 e) e2 |

  a2( cb8 d cb) d |
  e8( fk g fk) fk( e e d) |
  d8( cb cb b) d( cb b a) |
  b8( cb b a~ a4) r |
  d2( cb8 b a) a |
  b4( cc8 b a gb fc) fc |
  b8( a
  % Source page 4
  a8 gb gb e fc) e |
  gb4( fc8 e) e2 |

  e'4( e e) fk |
  e8( fk e) db( cc b~ b4) |
  b8( cc cc4) db8( e cc db) |
  \Triplet { fk8( e db } e2.) |
  fk8( e db cc b ab ab) b |
  cb8( d b cb) a2~ |
  a4 \Triplet { e'4( d8 } cb4 a8) b |
  cb4( b8 a) a2 |

  e'4( e e) fk |
  e8( fk e) db( cc b~ b4) |
  b8( cc cc4) db8( e cc db) |
  \Triplet { fk8( e db } e2.) |
  fk8( e db cc b ab ab) b |
  cb8( d b cb) a2~ |
  a4 \Triplet { e'4( d8 } cb4 a8) b |
  cb4( b8 a) a2 |
}

terennumThree = \relative e'' {
  e2 e8( db e fk) |
  g4~( g8 fk e d cb4) |
  cb4 a b cb |
  \Triplet { d8( cb d } e8 d cb b a4) |
  e'8( db e b) cb( a b gb) |
  a4 e'8( db) e4 r |
  e8( db e a,) e'( db e fk) |
  g4~( g8 fk e d cb4) |
  cb4 a b cb |
  \Triplet { d8( cb d } e8 d cb b a4) |
  e'8( db e b) cb( a b gb) |
  a2. r4 |
}

stichosFour = \relative e'' {
  e2( e8 db db) e |
  fc8( e fc e) e( d d cb) |
  cb2 e8( d d cb) |
  cb8( bfb bfb a~ a4) r |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4 a8) b |
  cb4( b8 a) a2 |

  e'2(
  % Source page 5
  e8 db db) e |
  fc8( e fc e) e( d d cb) |
  cb2 e8( d d cb) |
  cb8( bfb bfb a~ a4) r |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4 a8) b |
  cb4( b8 a) a2 |

  a'4( a a) e |
  fk8( e fk4) d( g8 fk) |
  fk8( e e d cb b a) b |
  cb8( d cb b~ b2) |
  b4~( \Triplet { b8 a b } cb4 b8) cb |
  e8( d d cb) cb( b~ b4~ |
  b4) \Triplet { e4( d8 } cb4 a8) b |
  cb4( b8 a) a2 |
}

terennumFour = \relative e'' {
  e2 e8( db e fk) |
  g4~( g8 fk e d cb4) |
  cb4 a b cb |
  \Triplet { d8( cb d } e8 d cb b a4) |
  e'8( db e b) cb( a b gb) |
  a4 e'8( db) e4 r |
  e8( db e a,) e'( db e fk) |
  g4~( g8 fk e d cb4) |
  cb4 a b cb |
  \Triplet { d8( cb d } e8 d cb b a4) |
  e'8( db e b) cb( a b gb) |
  a1 |
}

TheBreaks = {
  % Every phrase is four bars long
  \repeat unfold 38 { s1*4 \break }
}

MelodyForm = {
  \Sofyan
  \key a \nisaburek
  \HaneNoText "I." ""
  \stichosOne \bar "||"
  \HaneNoText \TerennumText ""
  \terennumOne \bar "||"
  \HaneNoText "II." ""
  \stichosTwo \bar "||"
  \HaneNoText \TerennumText ""
  \terennumTwo \bar "||"
  \HaneNoText "III." ""
  \stichosThree \bar "||"
  \HaneNoText \TerennumText ""
  \terennumThree \bar "||"
  \HaneNoText "IV." ""
  \stichosFour \bar "||"
  \HaneNoText \TerennumText ""
  \terennumFour \bar "|."
}

TerennumLyrics = \lyricmode {
  βαϊ βεϊ __ λου __ βαϊ βεϊ λου βεϊ λου __ βαϊ __ βεϊ __
  λου βαϊ __ βαϊ βαϊ __ βεϊ __ λου __ βαϊ βεϊ λου βεϊ λου __ βαϊ __ βεϊ __ λου
}

LyricsOne = {
  \new Lyrics \lyricsto "MelodyForm" {
    % stichosOne
    Τί __ με -- γά -- λη __ συμ -- φο -- ρά, __ τί __ η -- μέ -- ρα, __ τί ει -- δή -- σεις,
    τί __ με -- γά -- λη __ συμ -- φο -- ρά, __ τί __ η -- μέ -- ρα, __ τί ει -- δή -- σεις
    πρέ -- πει πια __ να __ με __ θρη -- νή __ και __ α -- να -- το -- λή __ και δύ -- σις.
    \TerennumLyrics
    % stichosTwo
    Ού -- τε έλ -- πι -- ζα πο -- τέ, __ ού -- "τ' ελ" -- πί -- ζω __ να~α -- να -- σά -- νω,
    ού -- τε έλ -- πι -- ζα πο -- τέ, __ ού -- "τ' ελ" -- πί -- ζω __ να~α -- να -- σά -- νω,
    είν' __ το ί -- διο __ να __ θαρ -- ρώ __ πως __ α -- ρά -- πην __ θα __ λευ -- κά -- νω.
    \TerennumLyrics
    % stichosThree
    Δεν __ τε -- λιό -- νει __ μια __ πλη -- γή __ και __ την δι -- α -- δέ -- χον -- "τ' άλ" -- λαις,
    δεν __ τε -- λιό -- νει __ μια __ πλη -- γή __ και __ την δι -- α -- δέ -- χον -- "τ' άλ" -- λαις,
    και __ σαν παύ -- σουν __ η __ μι -- κραίς, __ αρ -- χι -- νούν __ η __ πιο __ με -- γάλ -- λαις,
    και __ σαν παύ -- σουν __ η __ μι -- κραίς, __ αρ -- χι -- νούν __ η __ πιο __ με -- γάλ -- λαις.
    \TerennumLyrics
    % stichosFour
    Δεν __ η -- ξεύ -- ρω __ τί δη -- λοί, __ εις __ το χεί -- ρον __ να __ προ -- βαί -- νω,
    δεν __ η -- ξεύ -- ρω __ τί δη -- λοί, __ εις __ το χεί -- ρον __ να __ προ -- βαί -- νω,
    εί -- ναι κι~άλ -- λοι __ δυ -- στυ -- χείς, __ μα __ ε -- γώ __ τους __ υ -- περ -- βαί -- νω.
    \TerennumLyrics
  }
}

LyricsPrint = \markuplist {
  \vspace #1
  \fill-line {
    \column {
      "Τί μεγάλη συμφορά, τί ημέρα, τί ειδήσεις"
      "Πρέπει πια να με θρηνή και ανατολή και δύσις"
      "Ούτε έλπιζα ποτέ, ούτ' ελπίζω να ανασάνω"
      "Είν' το ίδιο να θαρρώ πως αράπην θα λευκάνω"
      \vspace #0.5
      "Δεν τελιόνει μια πληγή και την διαδέχοντ' άλλαις"
      "Και σαν παύσουν η μικραίς, αρχινούν η πιο μεγάλαις"
      "Δεν ηξεύρω τί δηλοί, εις το χείρον να προβαίνω"
      "Είναι κι άλλοι δυστυχείς, μα εγώ τους υπερβαίνω"
    }
  }
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\NisaburekText \BesteText}
  titleLC = \markup {\NisaburekTextLC \BesteTextLC}
  formUC = \BesteText
  formLC = \BesteTextLC
  subtitleText = \markup {"(Τί μεγάλη συμφορά, τί ημέρα, τί ειδήσεις)"}
  composername = \Anonim
  composerfield = \markup {\MuzikText \composername}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \SofyanText}
  tempopiece = \markup {""}
  musicsource = \markup {"Η Πανδώρα, ed. Theodoros Fokaeus, Istanbul, 1843–1846, pp. 1–5"}
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 28, 2026"}
}

\paper {
  ragged-last-bottom = ##f %t is default
  system-system-spacing.basic-distance = #14
  % The same pages on A4 and US Letter. The Greek fonts made US Letter one page longer
  max-systems-per-page = 8
}

\book {
  \score {
    <<
      \new Staff <<
        \new Voice = "BreaksForm" <<
          \TheBreaks
        >>
        \new Voice = "MelodyForm" <<
          \StaffOverrides \MelodyForm
        >>
        \LyricsOne
      >>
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

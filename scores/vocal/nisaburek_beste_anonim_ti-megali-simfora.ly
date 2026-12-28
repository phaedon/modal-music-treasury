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
  vay vey __ lu __ vay vey lu vey lu __ vay __ vey __
  lu vay __ vay vay __ vey __ lu __ vay vey lu vey lu __ vay __ vey __ lu
}

LyricsOne = {
  \new Lyrics \lyricsto "MelodyForm" {
    % stichosOne
    Ti __ me -- ga -- li __ sim -- fo -- ra, __ ti __ i -- me -- ra, __ ti i -- di -- sis,
    ti __ me -- ga -- li __ sim -- fo -- ra, __ ti __ i -- me -- ra, __ ti i -- di -- sis
    pre -- pi pya __ na __ me __ thri -- ni __ ke __ a -- na -- to -- li __ ke di -- sis.
    \TerennumLyrics
    % stichosTwo
    U -- te el -- pi -- za po -- te, __ u -- t'el -- pi -- zo __ na~a -- na -- sa -- no,
    u -- te el -- pi -- za po -- te, __ u -- t'el -- pi -- zo __ na~a -- na -- sa -- no,
    in' __ to i -- dyo __ na __ tha -- ro __ pos __ a -- ra -- pin __ tha __ lef -- ka -- no.
    \TerennumLyrics
    % stichosThree
    Den __ te -- lyo -- ni __ mya __ pli -- yi __ ke __ tin di -- a -- de -- hon -- t'al -- les,
    den __ te -- lyo -- ni __ mya __ pli -- yi __ ke __ tin di -- a -- de -- hon -- t'al -- les,
    ke __ san paf -- sun __ i __ mi -- kres, __ ar -- hi -- nun __ i __ pyo __ me -- ga -- les,
    ke __ san paf -- sun __ i __ mi -- kres, __ ar -- hi -- nun __ i __ pyo __ me -- ga -- les.
    \TerennumLyrics
    % stichosFour
    Den __ i -- kse -- vro __ ti di -- li, __ is __ to hi -- ron __ na __ pro -- ve -- no,
    den __ i -- kse -- vro __ ti di -- li, __ is __ to hi -- ron __ na __ pro -- ve -- no,
    i -- ne kyal -- li __ dis -- ti -- his, __ ma __ e -- go __ tus __ i -- per -- ve -- no.
    \TerennumLyrics
  }
}

LyricsPrint = \markuplist {
  \vspace #1
  \fill-line {
    \column {
      "Ti megali simfora, ti imera, ti idisis"
      "Prepi pya na me thrini ke anatoli ke disis"
      "Ute elpiza pote, ut'elpizo na anasano"
      "İn' to idyo na tharo pos arapin tha lefkano"
      \vspace #0.5
      "Den telyoni mya pliyi ke tin diadehont'alles"
      "Ke san pafsun i mikres, arhinun i pyo megales"
      "Den iksevro ti dili, is to hiron na proveno"
      "İne kyalli distihis, ma ego tus iperveno"
    }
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
}

\book {
  \score {
    <<
      \new Staff <<
        \new Voice = "BreaksForm" <<
          \TheBreaks
        >>
        \new Voice = "MelodyForm" <<
          \StaffOverides \MelodyForm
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

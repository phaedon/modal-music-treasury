\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%

% Drafted by tools/neumes_to_lilypond.py from
% neumes/rast-i-cedid_beste_ismail-dede-efendi_navek-i-gamzen.txt. The \sourceStaff marks count
% the lines of neumes on each page as staves.

navekiGamzen = \relative c' {
  % Source pages 1-2
  \sourceStaff "1.1" a'8( g8
  \question "Source 1.1: a plain sharp on the low Zo (ırak). Written as geveşt in every verse, but the book doesn't show its size"
  fk8 g8
  \question "Source 1.1: no sharp on this Zo, nor in 2.8 and 3.7. In 2.7, 3.11, 3.12, 4.6, 4.8 and 5.7 it has one, so F küçük mücenneb sharp is as likely"
  fb4 bfc8 a16 g16~
  g4) r4 g4. c8
  c8( d8 c8 bfc8 bfc8 c8 bfc8 a8) \sourceStaff "1.2" a4.( bfc8
  \question "Source 1.2: a trigorgon with a dot at its right, so four notes in a beat, one of them longer. That it's the last isn't certain. Also 2.6, 2.9 and 4.9"
  \tuplet 3/2 { a16 a16 a16 } bfc8 g4) r4 g8( a8 g4 a8 bfc8
  a8 bfc8 g8 \sourceStaff "1.3" a8 bfc4 c8 d8 |
  \tuplet 3/2 { c8 bfc8 a8~ } a8 bfc8 c8 bfc8 \tuplet 3/2 {
    \question "Source 1.3: a plain flat on Ke. Written as E bakiye flat, as in hüzzam, before this cadence on segâh. It could be E koma flat. Also 2.2, 2.10, 3.3, 4.10 and 5.2"
    efb8 d8 c8~
  }
  c8. bfc16) r4 d8( efb8 d8) c8
  c8( d8 c8 bfc8 bfc8 c8 \sourceStaff "1.4" bfc8 a8 bfc16 a16 bfc8 g4
  a8 bfc8 c8 d8) c8( bfc8 bfc16 a8.~ a4 c4
  \sourceStaff "1.5" \question "Source 1.5: a spot by the hyporoe may be a dot of the digorgon, which would make one of the three notes longer"
  \tuplet 3/2 { d8 c8 bfc8~ } bfc4 \tuplet 3/2 { c8 bfc8 a8~ } a4 |
  a8 bfc8 bfc8 a16 g16~ g4) r4
  g2 g4. g8
  \tuplet 3/2 { d'8( d8 c8 } \sourceStaff "2.1" \tuplet 3/2 { d8 d8 c8 } d4) r4 \tuplet 3/2 {
    \question "Source 2.1: the enharmonic fthora on the high Zo. Read as acem for every high Zo until the diatonic fthora at 2.4, and again from the fthora at 2.5 to the end. The same in verses 2 and 4"
    f8( f8 e8
  } d8 e8
  d8 e8 d8 c8 f8. e16 d8 f8 e4) r4
  \sourceStaff "2.2" e8.( d16 c8 e8 d4. c16 bfc16 |
  d8. c16 bfc8 d8 c4 c8
  \question "Source 2.2: a plain flat on Thi. Verse 4 has one too (5.2, at the left of the sign), and verse 2 none (3.2). It could belong to another note"
  dfb8
  c8 bfc8) r4 d8( efb8 efb8) d8
  \sourceStaff "2.3" g,8( a8 bfc8 c8 d8 d8 c8 bfc8 \tuplet 3/2 { c8 bfc8 a8~ } a8 c8
  \question "Source 2.3: the first two notes are quarters in the source, which makes the verse a beat too long. Verses 2 and 4 have a gorgon here"
  bfc8 c8 a8 bfc8) g4 r4 c4.( bfc8)
  \sourceStaff "2.4" c8( d8 c8 bfc8) c4 \tuplet 3/2 { f8( f8 e8) } |
  d4( \tuplet 3/2 { c8 bfc8 a8~ } a4 bfc8 c8
  d4) r4 d4. d8
  \sourceStaff "2.5" g4( fb8 a8 g4 g16 fb16 g8) f8.( e16 d8 f8
  e4) r4 e8.( d16 c8 e8 d4. c16 bfc16
  \sourceStaff "2.6" d8. c16 bfc8 d8 c16 c16 c8
  \question "Source 2.6: the dot is over the middle of the gorgon, so it could be sixteenth and dotted eighth. Verses 2 and 4 have even eighths"
  c8. bfc16 |
  \tuplet 3/2 { c8 bfc8 a8~ } a4 a16 e'8. d8 c8)
  \tuplet 3/2 { bfc16( bfc16 a16 } g8~ g2) r8 \sourceStaff "2.7" g8
  c2( c8 d8 c8 bfc8 bfc8 c8 bfc8 a8
  g16 c8. bfc8 a8) a8( g8 fk8 g8 fk4
  \question "Source 2.7: a plain flat on Vou, only in this verse. Written as kürdi. The other verses have segâh"
  bfk8 a16 g16~
  g4) r2. |
}

birTaraftanZulfun = \relative c' {
  % Source pages 2-3
  \sourceStaff "2.8" a'8( g8 fk8 g8 fb4 bfc8 a16 g16~
  g4) r4 g4. c8
  c8( d8 \sourceStaff "2.9" c8 bfc8 bfc8 c8 bfc8 a8) a4.( bfc8
  \tuplet 3/2 { a16 a16 a16 } bfc8 g4) r4 g8( a8 g4 \sourceStaff "2.10" a8 bfc8
  a8 bfc8 g8 a8 bfc4 c8 d8 |
  \tuplet 3/2 { c8 bfc8 a8~ } a8 bfc8 c8 bfc8 \tuplet 3/2 { efb8 d8 c8~ }
  c8. bfc16) r4 d8( efb8) d8( c8)
  \sourceStaff "2.11" c8( d8 c8 bfc8 bfc8 c8 bfc8 a8 bfc16 a16 bfc8 g4
  a8 bfc8 c8 d8) c8( bfc8 \sourceStaff "2.12" bfc8 a8~ a4 c4
  \tuplet 3/2 { d8 c8 bfc8~ } bfc4 \tuplet 3/2 { c8 bfc8 a8~ } a4 |
  a16 bfc8. bfc8 a16 g16~ g4) r4
  g2 g4. g8
  \sourceStaff "3.1" \tuplet 3/2 { d'8( d8 c8 } \tuplet 3/2 { d8 d8 c8 } d4) r4 \tuplet 3/2 { f8( f8 e8 } d8 e8
  d8 e8 d8 c8) \sourceStaff "3.2" f8.( e16 d8 f8 e4) r4
  e8.( d16 c8 e8 d4. c16 bfc16 |
  d8. c16 bfc8 d8 c4 c8 d8
  c8 bfc8) r4 \sourceStaff "3.3" d8( efb8 efb8) d8
  g,8( a8 bfc8 c8 d8 d8 c8 bfc8 \tuplet 3/2 { c8 bfc8 a8~ } a8 c8
  bfc8 c8 a8 bfc8) g4 r4 \sourceStaff "3.4" c4.( bfc8)
  c8( d8 c8 bfc8) c4 \tuplet 3/2 { f8( f8 e8) } |
  d4( \tuplet 3/2 { c8 bfc8 a8~ } a4 bfc8 c8
  d4) r4 \sourceStaff "3.5" d4. d8
  g4( fb8 a8 g4 g16 fb16 g8) f8.( e16 d8 f8
  e4) r4 e8.( d16 c8 e8 \sourceStaff "3.6" d4. c16 bfc16
  d8. c16 bfc8 d8 c16 c16 c8 c8 bfc8 |
  \tuplet 3/2 { c8 bfc8 a8~ } a4 a8. e'16 d8 c8
  bfc8. a16
  \question "Source 3.6: two dots here, which make this note a beat longer and the verse a beat too long. One dot was left out, but the extra beat could be elsewhere before the martyria"
  g2) r8 \sourceStaff "3.7" g8
  c2( c8 d8 c8 bfc8 bfc8 c8 bfc8 a8
  g16 c8. bfc8 a8) a8( g8 fk8 g8 fb4 bfc8 a16 g16~
  g4) r2. |
}

kakulunBend = \relative c' {
  % Source pages 3-4
  \sourceStaff "3.8" \question "Source 3.8: the fthora kliton on Thi. Read as nişâbur, with C bakiye sharp, B natural and F natural, until the diatonic fthora at 3.11. The F comes from the makam and isn't printed. At 3.10 it has a flat of its own, so elsewhere here it could be F bakiye sharp"
  d'2( cb4 f8 e16 d16~
  d4) r4 cb8( d8 cb8) d8
  e8( f8 e8 d4 g8 \sourceStaff "3.9" f8 e8) e8( d8 cb8 d8
  cb4 d4) r4 b8( cb8 d8 e8 d8 cb8
  d8 e8 d8 cb8 d4) r4 |
  \sourceStaff "3.10" d8( cb8 d8 e8 f8 e8 d8 cb8
  \tuplet 3/2 { d8 cb8 b8~ } b4~ b16 e8. e8) b8
  b16( a8.~ a4 a8
  \question "Source 3.10: worn, perhaps a flat. Written as kürdi. After the B natural of nişâbur it could also mean segâh, B koma flat"
  bfk8 a16 g16 fb16 g16 \sourceStaff "3.11" a4) r4
  a16( c8. bfc8 a8) a8( g8 fk8 g8 fk4 bfc8 a16 g16~
  g8. a16 bfc8 c8 d8 e8 fb8 g8) |
  \sourceStaff "3.12" a8( g8 fk8 g8 fk4 a8 g8
  \question "Source 3.12: worn. Only a gorgon, parts of the signs and the tops of the letters are left. The martyria at 4.3 agrees with this"
  g8 a8 g8) fb8( e8 fb8 e8) fb8
  g4.( fb8 g4. fb8) \sourceStaff "4.1" fb8( e8 fb8 g8
  fb16 e16 fb8 d4) r4 e8( fb8 e8 fb8 d4)
  r4 e8( fb8 e8 fb8 d4 |
  \sourceStaff "4.2" e8 f8 e8 d8 a'4 a8 g8
  \question "Source 4.2: a circle with a stem, under the sign. Read as a flat, so acem, but every other flat is above. It could be a fthora"
  f8. e16 d4
  \question "Source 4.2: the hard chromatic fthora of Pa on Ke. Read as hicaz on dügâh (B bakiye flat, C bakiye sharp) with acem, until the diatonic fthora at 4.3"
  e16 f8. f8) e8
  e8( d8 cb8 d8 cb4 e4 cb8. e16 \sourceStaff "4.3" d8 cb8
  bfb8 a8 g8 fb8) g4 r4 e'8( d8 d8 c8)
  d8( e8 d8 c8)
  \question "Source 4.3: a plain sharp between two signs. Its stem points to the oligon, so it is on Thi, written as bakiye. It could belong to the note before it, as C bakiye sharp"
  db4 e4 |
  d16( e8. \sourceStaff "4.4" e8 d8 c8. d16 d8 c8
  bfc8. a16 g4) a8( bfc8 a8) bfc8
  c8( d8 c8 d8 c16 d8. d8 c8) bfc4.( a16 g16
  \sourceStaff "4.5" a4) r2 a8( bfc8 c4 d4
  c4 d8. c16 bfc4 c8. bfc16 |
  a4 bfc8. a16 g8 a8 bfc8 a8
  a8 g8~ g4 \sourceStaff "4.6" a8 bfk8 bfk8) a8
  a16( g8.~ g8 a8 g4 g8 fb8 e8 fb8 e8 fb8
  g4 a8 bfc8) a8( g8 fk8 g8 fk4
  \sourceStaff "4.7" \question "Source 4.7: two strokes touch under the digorgon. If the first is a sign of its own, all from here is a step higher, but then the last note isn't the tonic"
  \tuplet 3/2 { a8 g8 fb8 }
  g2) r2 |
}

daimaCesmim = \relative c' {
  % Source pages 4-5
  \sourceStaff "4.8" a'8( g8 fk8 g8 fk4 \tuplet 3/2 { bfc8 a8 g8~ }
  g4) r4 g4. c8
  c8( d8 c8 bfc8 bfc8 c8 bfc8 a8) \sourceStaff "4.9" a4.( bfc8
  \tuplet 3/2 { a16 a16 a16 } bfc8 g4) r4 g8( a8 g4 a8 bfc8
  a8 bfc8 g8 a8 bfc4 \sourceStaff "4.10" c8 d8 |
  \tuplet 3/2 { c8 bfc8 a8~ } a8 bfc8 c8 bfc8 \tuplet 3/2 { efb8 d8 c8~ }
  c8. bfc16) r4 d8(
  \question "Source 4.10: no flat, where the other verses have one (1.3, 2.10)"
  e8 d8) c8
  c8( d8 c8 bfc8 bfc8
  \question "Source 4.11: the B flat after the C has no sign in the source, only a blank as wide as one, and its syllable. It was supplied from verses 1 and 2"
  c8 \sourceStaff "4.11" bfc8 a8 bfc16 a16 bfc8 g4
  a8 bfc8 c8 d8) c16( bfc8. bfc16 a8.~ a4 c4
  \sourceStaff "4.12" \tuplet 3/2 { d8 c8 bfc8~ } bfc4 \tuplet 3/2 { c8 bfc8 a8~ } a4 |
  a16 bfc8. bfc8 \tuplet 3/2 { a16 g16 a16 } g4) r4
  g2 g4. g8
  d'2. r4 \sourceStaff "5.1" \tuplet 3/2 { f8( f8 e8 } d8 e8
  d8 e8 d8 c8) f8.( e16 d8 f8 e4) r4
  e8.( d16 c8 e8 d4. c16 bfc16 |
  \sourceStaff "5.2" d8. c16 bfc8 d8 c4 c8 dfb8
  c8 bfc8) r4 d16( efb8. efb8) d8
  g,8( a8 bfc8 c8 d8 d8 \sourceStaff "5.3" c8 bfc8 \tuplet 3/2 { c8 bfc8 a8~ } a8 c8
  bfc8 c8 a8 bfc8) g4 r4 c4.( bfc8)
  c8( d8 c8 bfc8) c4 \sourceStaff "5.4" \tuplet 3/2 { f8( f8 e8) } |
  d4( \tuplet 3/2 { c8 bfc8 a8~ } a4 bfc8 c8
  d4) r4 d4. d8
  g4( fb8 a8 g4 \sourceStaff "5.5" g16 fb16 g8) f8.( e16 d8 f8
  e4) r4 e8.( d16 c8 e8 d4.
  \question "Source 5.5: the source has a blank for these two notes, with their digorgon and their syllable. They were supplied from the other verses"
  c16 bfc16)
  d8.( c16 bfc8 d8 \sourceStaff "5.6" c16 c16 c8 c8 bfc8 |
  \tuplet 3/2 { c8 bfc8 a8~ } a4 a16 e'8. d8 c8
  bfc8. a16 g4) r4. g8
  c2( c8 d8 \sourceStaff "5.7" c8 bfc8 bfc8 c8 bfc8 a8
  g16 c8. bfc8 a8) a8( g8 fk8 g8 fk4 bfc8 a16 g16~
  g4) r2. |
}

barlinesForm = \repeat unfold 24 { s4*24 }

% Each bar takes two lines.
breaksForm = {
  \autoLineBreaksOff
  \repeat unfold 24 { s4*14 \break s4*10 \break }
}

melodyForm = {
  \usul \Cenber 24/4
  \key g \rasticedid
  \navekiGamzen \bar "||"
  \HaneNoText "Στίχος ϐ΄." ""
  \birTaraftanZulfun \bar "||"
  \HaneNoText "Μιάν. Στίχος γ΄." ""
  \kakulunBend \bar "||"
  \HaneNoText "Στίχος δ΄." ""
  \daimaCesmim \bar "|."
}

% The words as they are printed. A dot before π, τ, δ or τζ is in the source.
verseOne = {
  \new Lyrics \lyricsto "melodyForm" {
    % navekiGamzen
    Αχ να -- ϐε -- κι γαμ -- ζε -- ζεμ κι χερ ·δεμ
    αχ πα -- γρι -- μι ·που -- ουρ χουν ϊ -- ·δερ
    ομ -- προύμ τζα -- νιμ α -- μαν
    ·πα -- γρι -- μι ·που -- ουρ χουν ϊ -- ·δερ ϐαϊ
    % birTaraftanZulfun
    Αχ ·πιρ τα -- ραφ -- ταν ζου -- ζουλ -- φουν α -- κλιμ
    αχ ·τα -- γι -- ·τιπ μετζ -- νου -- ου -- ουν ϊ -- ·δερ
    ομ -- προυμ τζα -- νιμ α -- μαν
    ·δα -- γι -- ·διπ μεζ -- νουν ϊ -- ·δερ ϐαϊ
    % kakulunBend
    Αχ κι̮α -- κι̮ου -- λουν μπεν -- ·δε -- ·δει -- λε -- μι -- ις -- κεν
    αγ ·που ·δι -- λι ·δι -- βα -- α -- νε -- ϊ
    ομ -- ·προυμ τζα -- νιμ α -- μαν
    ·που ·δι -- λι ·δι -- βα -- νε -- ϊ ϐαϊ
    % daimaCesmim
    Αχ ·δα -- ϊ -- μα τζες -- μι -- μιμ γκι -- νε
    ·πιλ -- ·πιλ -- μεμ νι -- τζουν εφ -- σου -- ου -- ουν ϊ -- ·δερ
    ομ -- ·προυμ ·τζα -- νιμ α -- μαν
    γι̮α νι -- τζουν εφ -- σουν -- ουν ϊ -- ·δερ ϐαϊ
  }
}

% The source has no poem of its own. These are the words under the notes, joined and in modern
% Turkish spelling.
poem = \markup {
  \fill-line {
    \column {
      \null
      "Nâvek-i gamzen ki her dem bağrımı pür-hûn ider"
      "Bir taraftan zülfün aklım dağıtıp mecnûn ider"
      "Kâkülün bend eylemişken bu dil-i dîvâneyi"
      "Dâimâ çeşmim yine bilmem niçün efsûn ider"
    }
  }
}

%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\RastiCedidText \BesteText}
  titleLC = \markup {\RastiCedidTextLC \BesteTextLC}
  formUC = \BesteText
  formLC = \BesteTextLC
  subtitleText = \markup {ΠΕΣΤΕ. ΜΑΚΑΜ ΡΑΣΤ ΤΖΕΔΙΤ (Nâvek-i gamzen ki her dem)}
  composername = \IsmailDedeEfendi
  composerdate = \IsmailDedeEfendiDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \CenberText}
  tempopiece = \markup {""}
  musicsource = "Θ. Παπα-Παράσχου Φωκαεύς, Η Πανδώρα, vol. 2 (1846), pp. 1–5"
  % Where to find it. These two aren't printed.
  sourcelink = "pp. 151–155 of a scan of the whole book, Πανδώρα.pdf"
  sourcefile = "Pandora_01_Rast_Navek-i_gamzen_Dede_Efendi.pdf"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {""}
}

\paper {
  ragged-last-bottom = ##t %t is default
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
        \verseOne
      >>
    >>
    \layout {
      \context { \Score \override SpacingSpanner.base-shortest-duration = #(ly:make-moment 1/32) }
    }
  }
  \poem
}

%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%

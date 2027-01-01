\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

haneOne = \relative c' {
  \Hane "I." ""
  \sourceStaff "23.1" g'4 a | a4 \tuplet 3/2 {bfc8( a bfc)} | a8[ g16( a)] g8[ fb] | g2~ |
  g8[ c bfc d] | c8[ bfc] a16( gb a bfc) | a8[( g) fb( e)] | d2~ |
  d8 r g( a) | \sourceStaff "23.2" bfc4 d8[ c16( d)] | c8[ bfc16( c)] bfc8[ a16( bfc)] | a2~ |
  a8 r a[ bfc16( c)] | bfc8[ a16( bfc)] a8[ g16( a)] | g8[ fb] g4~ | g8[ a bfc c] |
  d16( c) bfc-. c-. d4~ | \sourceStaff "23.3" d4 bfc8( c) | d4 e | e8[ \grace g8 f] e[ d] |
  c16[( bfc) a8-.] bfc[ c] | bfc4 a8 bfc | c4 d8 e | \appoggiatura f8 e8[( d) c( bfc)] |
  \appoggiatura d8 c8. bfc16 a4~ | a4 g8 a | \sourceStaff "23.4" bfc4 c8 d( | bfc8.) a16 g4 |
  g8[ \appoggiatura f'8 e d d] | d16( e) d-. c-. c( d) c-. bfc-. | d8[ c]
  \question "Source 23.4: this grace note is hard to read. Read as D. Is that right?"
  \appoggiatura d8 c[ bfc16 a] |
}

haneOneFirstEnding = \relative c' {
  \sourceStaff "23.4" a'2 |
}

haneOneSecondEnding = \relative c' {
  \sourceStaff "23.4" a'8[ a'16( g)] g f f e |
}

teslim = \relative c' {
  \HaneNoText "Teslim" ""
  \sourceStaff "23.5" f'2~ | f4. g16( f) | e4. f16( e) | d8[ c16( d)] c8[ bfc] |
  bfc16( c) bfc-. a-. a4 | a8[ \grace g'8 f] e[ d16( e)] | bfc8[ c] \grace g'8 f16 e d e | d2 |
  \grace f8 e4 c | \partial 4 \sourceStaff "23.6"
  \question "Source 23.6: a crossed-out E leaves this C alone, as a bar of one beat. Is it a cancelled repeat of the bar before, or should the C be a half note?"
  c4 | d4 \grace f8 e8. d16 | c4 \appoggiatura g'8 f16( e) d-. e-. |
  d8 c4 bfc8 | bfc8[ a]
  \question "Source 23.6: this grace note is hard to read. Read as C. Is that right?"
  \grace c8 bfc[ g] | a8[ g] e'16 d c d | c2 |
  \question "Source 23.6: this half note was read as G. It's high enough for A, but has no ledger line. Which is right?"
  g'2 | g8 a4 g8 | f16( g) f( e) d4 | \sourceStaff "23.7" e8 f4 e8 |
  e16 f e d c4 | d8[ e16( f)] e8[ d16( e)] | d8[ c16( d)] c8[ bfc] | \grace g'8 f16( e) d-. e-. d8[ c] |
  bfc4 a~ | a4 g8 a | bfc4 a8 bfc | bfc8[ \appoggiatura g'8 f e d] |
  \sourceStaff "23.8" d16 e d c c d c d | bfc8[ a] c[ bfc16( a)] |
}

teslimFirstEnding = \relative c' {
  \sourceStaff "23.8" a'8[ a'16( g)] g f f e |
}

teslimSecondEnding = \relative c' {
  \sourceStaff "23.8" a'2 | g4 d' |
}

haneTwo = \relative c' {
  \Hane "II." ""
  \sourceStaff "23.8"
  \question "Source 23.8: bars 67–82 were read as hicaz on D. Are the sizes of the accidentals right, and should B stay koma flat?"
  fb'4 d | fb16( efb) d-. efb-. d4 | c4 bfc | a8 g4. |
  \sourceStaff "23.9" c8 bfc4. | d4.( c8) | bfc4 a | r4 fb'8 g |
  g4 g16 a g fb | fb16( g) fb( efb) efb( fb) efb( d) | d16(
  \question "Source 23.9: is this F natural?"
  f!) d( c) c( d) c( bfc) | r8 g'4 fb8 |
  \sourceStaff "23.10" fb8[ efb] \appoggiatura fb8 efb[ d] | d4. fb16( g) | a2~ | a16 g g fb g4 |
  g16 f! f e f4 | f16( e) e( d) e4 | e16( d) d( c) d4 | r8 c4 bfc8 |
  a8 g4 r8 | \sourceStaff "23.11" f'16( e) d( e) d8[ c] | bfc4 a | a4 g8 a |
  bfc4 c8 d | bfc8[ a] g4~ | g8 f'[ e d] | d16( e) d( c) c( d) c( bfc) |
  bfc8[ a] c[ bfc16( a)] |
}

haneTwoFirstEnding = \relative c' {
  \sourceStaff "23.12"
  \question "Source 23.12: does this first ending lead into the Teslim? The page doesn't say so"
  a'8[ a'16( g)] g f f e |
}

haneTwoSecondEnding = \relative c' {
  \partial 4. \sourceStaff "23.12"
  \question "Source 23.12: the last word was read as “D.C.”. Could it be “Dal”? The segno has no partner, so where does it go back to?"
  \question "Source 23.12: this last bar is an eighth short in the source. Kept as written. How should it go?"
  a'4.-\MyRehearse #'(-2.0 . -2.0) "D.C." |
}

barlinesForm = { }

breaksForm = {
  % A line that starts with a grace note needs one here too
  % I. Hâne: 31 bars and two endings
  \repeat unfold 2 { s2*8 \break }
  s2*8 \break \grace s8
  s2*9 \break
  % Teslim: the tenth bar has only one beat
  s2*8 \break \grace s8
  s2 s4 s2*6 \break
  s2*8 \break
  s2*9 \pageBreak
  % II. Hâne
  \repeat unfold 3 { s2*8 \break }
}

melodyForm = {
  \usul \NimSofyan 2/4
  \key a \ussak
  \repeat volta 2 { \haneOne }
  \alternative {
    { \haneOneFirstEnding }
    { \haneOneSecondEnding }
  }
  \repeat volta 2 { \teslim }
  \alternative {
    { \teslimFirstEnding }
    { \teslimSecondEnding }
  }
  \haneTwo
  \MyVolta \markup {\volta-number "1."}
  \haneTwoFirstEnding \bar "||"
  \MyVoltaNext \markup {\volta-number "2."}
  \mark \markup {\musicglyph "scripts.segno"}
  \haneTwoSecondEnding \MyVoltaOff \bar "||"
}

usulCreate = { }

melodyFormMidi = { }

usulFormMidi = { }

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\UssakText \PesrevText}
  titleLC = \markup {\UssakTextLC \PesrevTextLC}
  formUC = \PesrevText
  formLC = \PesrevTextLC
  subtitleText = \markup {"(Πιστρέφη ουσάκη)"}
  composername = \TanburiOsmanBey
  composerdate = \TanburiOsmanBeyDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \HafifText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book I, p. 23"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 25, 2026"}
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

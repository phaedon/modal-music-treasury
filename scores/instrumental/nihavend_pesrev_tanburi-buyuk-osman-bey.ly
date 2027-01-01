\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOff
measures={}

sectionOne = \relative c'' {
  \sourceStaff "16.4" c4 d2 \tuplet 3/2 { c8[ bfk c] } |
  bfk4. bfk8 f'[ g f efk] |
  efk8[( f efk d)] d[( efk d c)] |
  bfk4 f'8[ efk] d16[( c bfk a)] bfk4 |
  \question "Source 16.4: this sign, like a 7 with a blob at its foot, was read as a quarter rest here and everywhere else. Is that right?"
  r4 d8[ efk] d[ efk d c] |
  \sourceStaff "16.5" c8[( bfk) bfk( a)] a[ g g fb] |
  % The source has no rest at the end of this bar; compare seven bars later
  g4. fb8 g[ fb] g
  \question "Source 16.5: the bar is an eighth short in the source. An eighth rest was added, to match bar 14. Is that right?"
  r |
  g4. fb8 g[ fb g a] |
  bfk4. a8 g4 fb |
  bfk4. a8 bfk[ a bfk c] |
  d16[ c d efk] d8[ c] bfk[ a]
  \question "Source 16.5: the last note is faded. Read as G. Is that right?"
  g4 |
  \sourceStaff "16.6" r4 d'8[( efk)] efk[( d)] d[( c)] |
  c8[( bfk)] bfk[( a)] a[( g)] g[( fb)] |
  g4. fb8 g[ fb] g r |
  d'4
  \question "Source 16.6: E flat in bars 15–23 is written as bakiye, as in hicaz on D. Is that right, above all at the edges of the passage?"
  efb8[ fb] efb4 d |
  d2 cb |
  d8[ efb d efb] fb[ g fb efb] |
  \sourceStaff "16.7" d4. g8 fb4 g |
  r4 fb8[ g] a bfk4 a16[( g)] |
  g4. fb16[( efb)] efb4. d16[( cb)] |
  d4 r8 fb g4 r |
  g4~ g16[ a( g fb)] fb4~ fb16[ g( fb efb)] |
  \sourceStaff "16.8" efb4~ efb16[ fb( efb d)] d8[ c] bfk4 |
  r4 c8[ bfk] c4 \tuplet 3/2 {
    \question "Source 16.8: F E F was read as a triplet, from an arc without a 3. The bar adds up only this way. Is that right?"
    { f8[ e f] }
  } |
  efk8 d4 c8 bfk4 a |
  r4 a8[ bfk] c4 d8[ c] |
  \sourceStaff "16.9" c8[ bfk a g] bfk[ a g fb] |
}

sectionOneFirstEnding = \relative c'' {
  \sourceStaff "16.9"
  \question "Source 16.9: does this first ending lead back to the opening? That is how it was read"
  g4. b8 c4 r |
}

sectionOneSecondEnding = \relative c'' {
  \sourceStaff "16.9"
  \question "Source 16.9: does this second ending lead into the next section? That is how it was read"
  g4. a8
  \question "Source 16.9: B flat comes from the key signature here, but bars 28 and 43 have a written B natural. Is that right?"
  bfk4 r |
}

sectionTwo = \relative c'' {
  \sourceStaff "16.9" bfk2 f! |
  \tuplet 3/2 { g8[ f g] } \tuplet 3/2 { a[ g a] } bfk2 |
  \sourceStaff "16.10" r4 a8[ bfk] a4 g |
  fb2 d |
  r4 a'8[ bfk] a4 g |
  a8[ bfk16( c)] bfk8[ a] a[ g16( a)] g8[ fb] |
  g2~ g4 r |
  a16[( g a bfk)] a8[ g] fb2 |
  r4 a8[ g] fb[
  \question "Source 16.10: E flat in bars 38 and 39 is written as bakiye, as in hicaz on D. Is that right?"
  efb] d4 |
  \sourceStaff "16.11" r4 d8[ efb] fb4 g |
  a4. bfk8 c4 d |
  c4 d8[ efk] efk[ efk d c] |
  c8[ bfk bfk a] a[ g g fb] |
  g4. b8 c4 r |
  c8 d4 c8 bfk[ a] g[ a] |
  \sourceStaff "16.12" c8 d4 c8 bfk[ a] g r |
  d'8 efk4 d8 d[ c bfk c] |
  d8[ efk d c] c4 bfk |
  r4 a'8[ bfk!] a4 g |
  fb4
  \question "Source 16.12: E flat in this bar is written as bakiye, as in hicaz on D. Is that right?"
  efb8[ d] efb[ d] cb4 |
}

sectionTwoFirstEnding = \relative c'' {
  \sourceStaff "16.13"
  \question "Source 16.13: ending 1 was read as repeating this section. Is that right?"
  d4. fb8 g4 r |
}

sectionTwoSecondEnding = \relative c'' {
  \sourceStaff "16.13"
  \question "Source 16.13: does ending 2 repeat the section again? The source has only a double barline here, so no repeat sign was added"
  g4. a8
  \question "Source 16.13: B flat comes from the key signature here, but bars 28 and 43 have a written B natural. Is that right?"
  bfk4 r |
}

sectionTwoThirdEnding = \relative c'' {
  \sourceStaff "16.13"
  \question "Source 16.13: where does the piece end? There is a “D.C.”, but no “Fine”"
  \question "Source 16.13: ending 3 was read as the last time, and then D.C. Is that right?"
  g4. fb'8 g4 r-\MyRehearse #'(0 . -1) "D.C." |
}

barlinesForm = { }

breaksForm = {
  % sectionOne: 27 bars and two endings, in groups of seven
  \repeat unfold 3 { s1*4 \break s1*3 \break }
  s1*4 \break
  s1*4 \pageBreak
  % sectionTwo: 20 bars and three endings
  \repeat unfold 2 { s1*4 \break s1*3 \break }
  s1*4 \break
}

melodyForm = {
  \usul \Sofyan 4/4
  \defaultTimeSignature
  \tupletUp
  \key g \nihavend
  \repeat volta 2 { \sectionOne }
  \alternative {
    { \sectionOneFirstEnding }
    { \sectionOneSecondEnding }
  }
  \sectionBreak
  % The source has no repeat sign after the second ending
  \bar ".|:-||"
  \sectionTwo
  \MyVolta \markup {\volta-number "1."}
  \sectionTwoFirstEnding \bar ":|."
  \MyVoltaNext \markup {\volta-number "2."}
  \sectionTwoSecondEnding \bar "||"
  \MyVoltaNext \markup {\volta-number "3."}
  \sectionTwoThirdEnding \MyVoltaOff \bar "||"
}

usulCreate = { }

melodyFormMidi = { }

usulFormMidi = { }

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\NihavendText \PesrevText}
  titleLC = \markup {\NihavendTextLC \PesrevTextLC}
  formUC = \PesrevText
  formLC = \PesrevTextLC
  subtitleText = \markup {"(Πιστρέφ. Νεαβέν.)"}
  composername = \TanburiOsmanBey
  composerdate = \TanburiOsmanBeyDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  % The source doesn't name the usul
  usulname = \markup {\UsuluText \DevriKebirText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book I, p. 16"}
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

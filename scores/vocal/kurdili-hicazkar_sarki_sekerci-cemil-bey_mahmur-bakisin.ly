\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

% A row of dots from one note to the next, as in the source
dottedLine = {
  \once \override Glissando.style = #'dotted-line
  \once \override Glissando.thickness = #3
  \once \override Glissando.minimum-length = #7.5
  \once \override Glissando.bound-details.left.padding = #2.5
  \once \override Glissando.springs-and-rods = #ly:spanner::set-spacing-rods
}

mahmurBakisin = \relative c'' {
  \sourceStaff "54.9"
  \question "Source 54.9: words, line 1: he wrote «πακισή», so the words have “bakışı”. The title has “bakışın”. Which is right?"
  \question "Source 54.9: the source only says 4/4. Is the usul Sofyân?"
  g'4
  \question "Source 54.9: the high A has no sign. Written as A natural, but the makam has A flat. Is that right?"
  a8[ bfk] a[ g] fb[
  \question "Source 54.9: E flat next to F sharp is written as bakiye, as in hicaz on D. Should it be küçük mücenneb?"
  efb] |
  fb16[ g
  \question "Source 54.9: the high A has no sign. Written as A natural, but the makam has A flat. Is that right?"
  a bfk] a[ g
  \question "Source 54.9: the second group was read as A G G A. Is this third note F sharp?"
  g a] g8[ fb16 g] g4 |
  g4 bfk8[
  \question "Source 54.9: the high A has no sign. Written as A natural, but the makam has A flat. Is that right?"
  a] g[ fb]
  \question "Source 54.9: E flat next to F sharp is written as bakiye, as in hicaz on D. Should it be küçük mücenneb?"
  efb[ d] |
  \question "Source 54.9: E flat next to F sharp is written as bakiye, as in hicaz on D. Should it be küçük mücenneb?"
  efb8[ d] g[ fb16 g] fb[ efb
  \question "Source 54.9: the high A has no sign. Written as A natural, but the makam has A flat. Is that right?"
  a g] fb[ efb \slashedGrace fb8 efb16 d] |
  % The source has a bracket over this bar, without a number. There is no closing
  % repeat sign after it.
  \MyVolta ""
  \sourceStaff "54.10"
  \question "Source 54.10: the bracket over this bar has no number, and the first section has no closing repeat. Does the section repeat?"
  d4 c8[ g'16 f] e[ f g8] g4 |
  \MyVoltaOff
  \bar ".|:-||"
}

vallahiGuzel = \relative c'' {
  \CustomSegno "" ""
  \repeat volta 2 {
    \sourceStaff "54.10"
    \question "Source 54.10: words, line 2: “gözleri” is as he wrote it. Should it be “gözlerin”?"
    \question "Source 54.10: what is this segno for? There is no instruction. Possibly return to here from the one before bar 17, and end with bar 17"
    g'8[ f efk d] efk[ f] g8.[ f16] |
    f8[ efk d c] bfk16[ c d8] d4 |
    % A row of dots goes up from the last note of this bar to the next bar
    d8[ efk f d] c[ c16 bfk] afk8[ g16 \dottedLine
    \question "Source 54.10: a row of dots goes from this note to the next bar. What does it mean? Printed as a dotted glissando"
    f\glissando] |
    efk'8.[ d16] c8[ bfk c bfk] afk[ afk16 g] |
  }
  \alternative {
    { \sourceStaff "54.11" g4 e'16[ f g f] e[ f g8] g4 | }
    { g,4 d'16[ efk d c] b[ c d8] d4 | }
  }
  \bar "||"
}

birKere = \relative c'' {
  \sourceStaff "54.11" c4 d8 d4 ~ d c8 |
  % The last note has no dot in the source, which leaves the bar an eighth short
  g'4 f16[ efk] efk32[ d efk f] efk16[ d]
  \question "Source 54.11: the bar is an eighth short in the source, so this D was dotted. Should the F and E before it be eighths instead?"
  d4. |
  \slashedGrace d8 g4 bfk8[
  \question "Source 54.11: the high A has no sign. Written as A natural, but the makam has A flat. Is that right?"
  a] g[ fb
  \question "Source 54.11: E flat next to F sharp is written as bakiye, as in hicaz on D. Should it be küçük mücenneb?"
  efb d] |
  \sourceStaff "54.12" efk8[ d] g[
  \question "Source 54.12: F natural and E flat küçük mücenneb in this bar, but the similar bar 4 has F sharp. Is that right?"
  f] efk[
  \question "Source 54.12: the high A has no sign. Written as A natural, but the makam has A flat. Is that right?"
  a16 g] f[ efk \slashedGrace f8 efk16 d] |
  % One bracket without a number covers both of these bars
  \MyVolta ""
  \question "Source 54.12: bars 16 and 17 share a bracket without a number, and there is no closing repeat. How should they be played?"
  d4 c8[ e16 f] e[ f g8] g4 \bar "||" |
  \question "Source 54.12: what is this segno for? There is no instruction. Possibly return to the one in bar 6, and end with this bar"
  g,4-\MySegno #'(0 . 0) c16[ bfk afk g] f[ afk g8] g4 |
  \MyVoltaOff
  \bar ".|:-||"
}

meyan = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "54.12" g'8[ f e] d8.[ e16] f8 r r |
    \sourceStaff "54.13" f8[ efk d] c8.[ d16] efk8 r r |
    efk8[ d c
    \question "Source 54.13: B natural and E natural in this bar, but the similar bar 24 has neither. Is that right?"
    b] c[ d e f] |
    % The sixth of the beamed notes, D, has only one beam in the source
    g4 f16[ efk] efk32[ d efk f efk16
    \question "Source 54.13: this D, the sixth note of the long beamed run, is an eighth in the source, which makes the bar too long. Written as a sixteenth. Is that right?"
    d] d[ c] d[ efk f
    \question "Source 54.13: the high A has no sign. Written as A natural, but the makam has A flat. Is that right?"
    a] |
    g8[ f e] d8.[ e16] f8 r r |
    \sourceStaff "54.14" f8[ efk d] c8.[ d16] efk8 r r |
    efk8[ d c bfk] c[ d efk f] |
    d16[ efk d c] \slashedGrace d8 c16[ bfk
    \question "Source 54.14: this note is written over a flat sign. Read as B flat. Is that right?"
    bfk afk] afk[ g g8] \dottedLine
    \question "Source 54.14: a row of dots goes from this note to the next. What does it mean? Printed as a dotted glissando"
    g\noBeam\glissando
    \question "Source 54.14: the high A has no sign. Written as A natural, but the makam has A flat. Is that right?"
    a'\noBeam |
  }
}

barlinesForm = { }

breaksForm = {
  % mahmurBakisin
  s1*3 \break
  s1*2 \break
  % vallahiGuzel
  s1*4 \break
  s1*2 \break
  % birKere
  s1*3 \break
  s1*3 \break
  % meyan
  \repeat unfold 2 { s1*4 \break }
}

melodyForm = {
  \usul \Sofyan 4/4
  \key g \kurdilihicazkar
  \mahmurBakisin \sectionBreak
  \vallahiGuzel \sectionBreak
  \birKere \sectionBreak
  \meyan
}

poem = \markuplist {
  \vspace #1
  \fill-line {
    \column {
      "Mahmur bakışı âşıka bin lutfa bedeldir"
      "Vallâhi güzel gözleri billâhi güzeldir"
      "Bir kere nigâh etmesi aksâ-yı emeldir"
    }
    % His own spelling, in Greek letters
    \override #'(greek-font . "GFS DidotClassic") \column {
      "Μαχμοῦρ πακισή ἄσικα πίν λουτφα πετέλτιρ"
      "βαλαϊ κουζέλ κουζλερή πίλιαϊ κουζέλ τηρ"
      "πίρ κερέ νικιάχ ἡτμισή ἀκσαϊ εμίλ τηρ"
    }
  }
}

usulCreate = {
  %\SofyanPattern
}

melodyFormMidi = {}

usulFormMidi = {}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\KurdiliHicazkarText \SarkiText}
  titleLC = \markup {\KurdiliHicazkarTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {"(Mahmur bakışın âşıka bin lutfa bedeldir – Μαχμούρ Πακισή)"}
  composername = \SekerciCemilBey
  composerdate = \SekerciCemilBeyDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \SofyanText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book II, p. 54"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 26, 2026"}
}

\paper {
  markup-system-spacing.padding = #3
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
      %\new DrumStaff << \kudumStaff \UsulForm >>
    >>
    \layout {
    }
  }
  \poem
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

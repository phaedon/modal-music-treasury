\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

zemin = \relative c'' {
  \sourceStaff "68.10"
  \question "Source 68.10: this grace note is hard to read. Read as A. Is that right?"
  \slashedGrace a8
  \question "Source 68.10: words, lines 2 and 4: “Taran dil”, spelled «ταράν τίλ», couldn't be identified. What is it?"
  \question "Source 68.10: words, line 1: the page seems to read “yâri”, but League's dissertation has “bari”. Which is right?"
  \question "Source 68.10: no usul is named. Yürük Semâî was chosen for the 6/8. Is that right?"
  d4. d4 e8 |
  fb4 g8 a4 g8 |
  fb4 d8 fb8[ e d] |
  cb4 b8 a8 r r |
  \question "Source 68.10: this grace note is hard to read. Read as A. Could it be G?"
  \slashedGrace a8 d4. d4 e8 |
  fb4 g8 b8[ a g] |
  fb8[ e d] cb[ d e] |
  \sourceStaff "68.11" d4. d8 r r |
}

nakarat = \relative c'' {
  \CustomSegno "" ""
  \sourceStaff "68.11"
  \question "Source 68.11: this grace note is hard to read. Read as E. Is that right?"
  \slashedGrace e8
  \question "Source 68.11: this segno was read as the return to the nakarat, with the fermata at bar 16 as the likely end. Is that right?"
  d8[\p cb b] a4 b8 |
  \question "Source 68.11: the line over the repeated C sharps was read as a tie. Is that right?"
  cb4.~ cb4. |
  a8[\< b cb] d8[\> cb b] |
  % The source has a dotted quarter for the first note, an eighth too long
  \question "Source 68.11: this A is dotted in the source, which makes the bar an eighth too long. The dot was dropped, as in bar 36. Is that right?"
  a4 g8 fb4. |
  fb4\! g8 a4 b8 |
  d8[ cb b] a4 fb8 |
  \sourceStaff "68.12" a8[ g fb] eb[ fb g] |
  fb4. fb8 r r |
  \textEndMark \markup \musicglyph "scripts.ufermata"
}

meyan = \relative c'' {
  \sourceStaff "68.12" fb4.\f
  \question "Source 68.12: this grace note is hard to read. Read as D. Is that right?"
  \slashedGrace d8 fb4. |
  e8[ fb g] fb4. |
  e4.\p e4 d8 |
  g8[ fb e] d4. |
  fb4.\f
  \question "Source 68.12: this grace note is hard to read. Read as D. Is that right?"
  \slashedGrace d8 fb4. |
  \sourceStaff "68.13" e8[ fb g] b[ a g] |
  fb8[ e d] cb[ d e] |
  d4. d8[
  \question "Source 68.13: C has no sharp in the source. Written as C sharp. Is that right?"
  cb16 d] e8 |
}

meyanTwo = \relative c'' {
  \CustomSegno "" ""
  \sourceStaff "68.13"
  \question "Source 68.13: what is this second segno for? There is no “D.S.” in the source"
  a16[\p d] fb8[ fb] a,16[ d] fb8[ fb] |
  e8[ fb g] fb4. |
  a,16[ cb] e8[ e] a,16[
  \question "Source 68.13: the first C sharp was taken to last through the bar. Is this one sharp too?"
  cb] e8[ e] |
  \sourceStaff "68.14" d16[ fb] e[ d] cb[ b] a4. |
  a16[\p d] fb8[ fb] a,16[ d] fb8[ fb] |
  \question "Source 68.14: the sizes of the B and A flats are uncertain. Written as bakiye. Is that right?"
  { bfb8[ a afb] } g4. |
  \question "Source 68.14: the hairpins in bars 31–33, between staves 68.13 and 68.14, were given to 68.14. Do they belong to 68.13?"
  fb8[\> e fb] a[ g fb] |
  d4. d8 r r\! |
}

nakaratTwo = \relative c'' {
  \sourceStaff "68.14"
  \question "Source 68.14: this grace note is hard to read. Read as E. Is that right?"
  \slashedGrace e8 d8[\< cb b] a4 b8 |
  % A wavy pencil line over the bar, without "tr"
  \once \override TrillSpanner.bound-details.left.text = ##f
  \sourceStaff "68.15"
  \question "Source 68.15: the line over the repeated C sharps is very faint. Read as a tie. Is that right?"
  \question "Source 68.15: what is the wavy pencil line over this bar? It could be a trill, vibrato or a hold. Printed without “tr”"
  cb4.~\f\startTrillSpan cb4. |
  a8[\stopTrillSpan b cb] d[ cb b] |
  % The barline is thickened in pencil, with a wavy line after it
  a4 g8
  \question "Source 68.15: a thick barline and a wavy line come after this bar. Do they mark an earlier ending? Printed as a double barline"
  fb4. \bar "||"
  fb4 g8 a4 b8 |
  d8[ cb b]
  \question "Source 68.15: three eighths here, A G F, but the similar bar 14 has a quarter and an eighth. Kept as written. Is that right?"
  { a[ g fb] } |
  a8[ g fb] eb[ fb g] |
  fb4 fb8 fb r r |
}

barlinesForm = { }

breaksForm = {
  % The grace skips match the grace notes that start a line
  % zemin
  \grace s8 s2.*4 \break
  \grace s8 s2.*4 \break
  % nakarat
  \grace s8 s2.*4 \break
  s2.*4 \break
  % meyan
  s2.*4 \break
  s2.*4 \break
  % meyanTwo
  s2.*4 \break
  s2.*4 \break
  % nakaratTwo
  \grace s8 s2.*4 \break
  s2.*4
}

melodyForm = {
  \usul \YurukSemai 6/8
  \key fb \ferahnak
  \zemin \bar "||" \sectionBreak
  \nakarat \bar "||" \sectionBreak
  \meyan \bar "||" \sectionBreak
  \meyanTwo \sectionBreak
  \nakaratTwo \bar "|."
}

poem = \markuplist {
  \vspace #1
  \fill-line {
    \column {
      "Hoş yaratmış yâri ezel"
      "Taran dil (?) gayet güzel"
      "Medhinde çok şarkı gazel"
      "Taran dil (?) gayeti güzel"
    }
    % His own spelling, in Greek letters
    \override #'(greek-font . "GFS DidotClassic") \column {
      "Χός γιέρ ατμίς γιαρί ἐζέλ"
      "ταράν τίλ καγιάτ κουζέλ"
      "μετχιντί τσόκ σάρκή καζέλ"
      "ταράν τίλ καγιατή κιοζέλ"
    }
  }
}

usulCreate = {
  %\YurukSemaiPattern
}

melodyFormMidi = {}

usulFormMidi = {}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\FerahnakText \SarkiText}
  titleLC = \markup {\FerahnakTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {"(Hoş yaratmış – Φαιρνάκ)"}
  composername = \NikogosAga
  composerdate = \NikogosAgaDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \YurukSemaiText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book II, p. 68"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 26, 2026"}
}

\paper {
  ragged-last-bottom = ##t
  max-systems-per-page = 6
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

\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

% The source is written a tone higher, with B as the tonic.
sectionOne = \relative c'' {
  \partial 4
  \repeat volta 2 {
    \sourceStaff "6.1"
    \question "Source 6.1: no usul is named. Nim Sofyân was chosen from the 2/4. Is that right?"
    c8 dfb |
    \question "Source 6.1: this grace note D has no sign. Written as D flat bakiye. Is that right?"
    \slashedGrace dfb8 c8[( dfb) c( bfc)] |
    c8[( dfb) e f] |
    \slashedGrace f8 e8[( dfb) c-. dfb-.] |
    c8. bfc16 \slashedGrace c8 bfc16( a) g8 |
    g8 a4 bfc8 |
    \sourceStaff "6.2" c8[( dfb)
    \question "Source 6.2: this grace note D has no sign. Written as D flat bakiye. Is that right?"
    \slashedGrace dfb8 bfc8
    \question "Source 6.2: this grace note D has no sign. Written as D flat bakiye. Is that right?"
    \slashedGrace dfb8 c8] |
    a4 \slashedGrace a8 g8 fb16( g) |
    a4 c8 dfb |
    e4 f |
    g8[( a) g-. f-.] |
    e8[ \slashedGrace g8 f8 e(
    \question "Source 6.2: the last D has no sign. Written as D flat bakiye. Is that right?"
    dfb)] |
    c4. dfb8 |
    \sourceStaff "6.3" c8.[( dfb16) c8-. bfc-.] |
    a8.[( g16) a8 bfc] |
    c8[( g) a bfc] |
    c4 r |
  }
}

sectionTwo = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "6.3" c8[( dfb)
    \question "Source 6.3: this grace note D has no sign. Written as D flat bakiye. Is that right?"
    \slashedGrace dfb8 c8( bfc)] |
    c8[( dfb) e-. \slashedGrace g8 f8] |
    \question "Source 6.3: the small curve under the grace note was read as a slur. The bar is written over a correction"
    \acciaccatura f8 e8[( dfb) c-. dfb-.] |
    \sourceStaff "6.4" c8. bfc16 \slashedGrace c8 bfc16( a) g8 |
    g8 a4 bfc8 |
    c8[( dfb) bfc-. c-.] |
    a4 \slashedGrace a8 g8 fb16( g) |
    a4 a8( bfc) |
    c8[ dfb
    \question "Source 6.4: this grace note D has no sign. Written as D flat bakiye. Is that right?"
    \slashedGrace dfb8 c8 bfc] |
    a8 g4. |
    \sourceStaff "6.5" d'4 \tuplet 3/2 {
      \question "Source 6.5: the curve over the triplet was read as a slur. Is it only the triplet mark?"
      c16[( bfc a)]
    } bfc16[ c] |
    bfc8.(
    \question "Source 6.5: D natural is written only in bar 27, and carried through to bar 29. Should bars 28 and 29 go back to D flat?"
    d16) \slashedGrace e8 d8.( c16) |
    \slashedGrace d8 c8. bfc16 \slashedGrace c8 bfc8. a16 |
    a4 e' \bar "||"
    \question "Source 6.5: the sign over this note looks like “<”. Read as an accent. Is that right?"
    f4.-> r8 |
    a4 g16( f e dfb) |
    \sourceStaff "6.6" c4 g'32( a g f) e16( g) |
    f8. c16 dfb8 e16( g) |
    f4 r |
    c8[( dfb) c-. bfc-.] |
    c8[( dfb) e \slashedGrace g8 f8] |
    \slashedGrace f8 e8[( dfb) c-. dfb-.] |
    \sourceStaff "6.7" c8. bfc16 \slashedGrace c8 bfc16( a) g8 |
    g8 a4 bfc8 |
    c8[( dfb) bfc-. c-.] |
    a4 \slashedGrace a8 g8 fb16( g) |
    a4 a8( bfc) |
    c8[( dfb)
    \question "Source 6.7: this grace note D has no sign. Written as D flat bakiye. Is that right?"
    \slashedGrace dfb8 c8-. bfc-.] |
    a8 g4. |
    \sourceStaff "6.8" d'4 \tuplet 3/2 {
      \question "Source 6.8: the curve over the triplet was read as a slur. Is it only the triplet mark?"
      c16[( bfc a)]
    }
    \question "Source 6.8: these two notes are eighths in the source, which makes the bar too long. Written as sixteenths, as in bar 27. Is that right?"
    { bfc16[( c)] } |
    bfc8.(
    \question "Source 6.8: D natural is written only in bar 46, and carried through to bar 48. Should bars 47 and 48 go back to D flat?"
    d16) \slashedGrace e8 d8.( c16) |
    \slashedGrace d8
    \question "Source 6.8: a dotted eighth, a sixteenth and a sixteenth rest in the source, which makes the bar too long. The dot was dropped. Is that right?"
    { c8( bfc16) r } \slashedGrace c8 bfc8. a16 |
    a4. r8 |
  }
}

sectionThree = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "6.8" a8.
    \question "Source 6.8: B flat is written as küçük mücenneb. Should it be bakiye? Bar 51 goes back to B koma flat"
    bfk16 a16( bfk) g8 |
    a4 bfc |
    \sourceStaff "6.9" c8. dfb16 c16( dfb) c-. bfc-. |
    c4 g |
    c8[ dfb e f] |
    g4 f16( e f e) |
    \question "Source 6.9: the small curve under the grace note was read as a slur. Is that right?"
    \acciaccatura f8 \tuplet 3/2 {
      \question "Source 6.9: the curve over the triplet was read as a slur. Is it only the triplet mark?"
      e8( dfb e)
    } \tuplet 3/2 { dfb8-.( c-. dfb-.) } |
    \sourceStaff "6.10"
    \question "Source 6.10: D has no sign in this bar. Written as D flat bakiye. Is that right?"
    dfb4~ dfb32 c( bfc c bfc8) |
    c8[ dfb e g] |
    f4. e8 |
    \question "Source 6.10: the small curve under the grace note was read as a slur. Is that right?"
    \acciaccatura g8 f16 e f g f8 e |
    \question "Source 6.10: a dotted eighth, a sixteenth and a sixteenth rest in the source, which makes the bar too long. The dot was dropped. Is that right?"
    { dfb8 c16 r }
    \question "Source 6.10: this grace note D has no sign. Written as D flat bakiye. Is that right?"
    \slashedGrace dfb8 c8. bfc16 |
    a8
    \question "Source 6.10: B flat is written as küçük mücenneb. Should it be bakiye? Bar 63 goes back to B koma flat"
    bfk4 a8 |
    \sourceStaff "6.11" \tuplet 5/4 {
      \question "Source 6.11: five 32nds, an eighth and a quarter in the source, which don't fill the bar evenly. The five are written as a quintuplet. Is that right?"
      { dfb32( c dfb e dfb }
    } c8) bfc4 |
    \question "Source 6.11: this grace note D has no sign. Written as D flat bakiye. Is that right?"
    \slashedGrace dfb8
    \question "Source 6.11: a dotted eighth, a sixteenth and a sixteenth rest in the source, which makes the bar too long. The dot was dropped. Is that right?"
    { c8( bfc16) r } \slashedGrace c8 bfc8( a16) r |
    a4 r |
  }
}

barlinesForm = { }

breaksForm = {
  % sectionOne
  \partial 4
  s4
  \repeat unfold 4 { s2*4 \break }
  % sectionTwo
  s2*5 \break
  s2*5 \break
  s2*4 \break
  s2*5 \break
  s2*5 \break
  s2*5 \break
  s2*4 \break
  % sectionThree
  \repeat unfold 4 { s2*4 \break }
}

melodyForm = {
  \usul \NimSofyan 2/4
  \key a \saba
  \sectionOne \sectionBreak
  \sectionTwo \sectionBreak
  \sectionThree
}

usulCreate = {
  %\NimSofyanPatternOne
}

melodyFormMidi = {}

usulFormMidi = {}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\SabaText \SarkiText}
  titleLC = \markup {\SabaTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {"(Σαρκί σαπάχ)"}
  composername = \Anonim
  composerfield = \markup {\MuzikText \composername}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \NimSofyanText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book I, p. 6"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 25, 2026"}
}

\paper {
  max-systems-per-page = 8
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
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

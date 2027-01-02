\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

benBuyiVefa = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "54.1"
    \question "Source 54.1: words, line 1: the first word is spelled «Πίρ», but the words have “Ben”, as in the request. Is that right?"
    g4 d' a8 |
    c16[ bfk bfk a] g4. |
    d'16[ efb d cb] d[ efb fb g a fb] |
    fb16[
    \question "Source 54.1: E flat next to F sharp is written as küçük mücenneb. Should it be bakiye, as in hicaz on D? Bar 3 has already been changed to that"
    efk efk d] d4. |
    d8[ c16 b] c8[ d efk] |
    \sourceStaff "54.2" fb16[ g a
    \question "Source 54.2: the note over one ledger line was read as B flat and not C. Is that right?"
    bfk] a[ g fb
    \question "Source 54.2: E flat next to F sharp is written as küçük mücenneb. Should it be bakiye, as in hicaz on D? Bar 3 has already been changed to that"
    efk d8] |
    a'8[ g16 fb] a[ g fb
    \question "Source 54.2: E flat next to F sharp is written as küçük mücenneb. Should it be bakiye, as in hicaz on D? Bar 3 has already been changed to that"
    efk]
    \question "Source 54.2: this grace note is hard to read. Read as F sharp. Is that right?"
    \acciaccatura fb8 efk16[ d] |
    % The source has a bracket over this bar, without a number
    \MyVolta ""
    \question "Source 54.2: the bracket over this bar has no number, and there is no second ending. What is it for?"
    d4 g,16[ a bfk c] d8 |
    \MyVoltaOff
  }
}

% The source has no opening repeat sign here or in the next section, only the
% closing one after the first ending
aldimBoyumun = \relative c'' {
  \CustomSegno "" ""
  \sourceStaff "54.2"
  \question "Source 54.2: words, line 2: «πογιου μοῦν» was read as “boyumun”. Could it be “boyunun”?"
  \question "Source 54.2: what is this segno for? The one in bar 26 probably means “return to this one”, but there is no end point"
  \question "Source 54.2: this section has a closing repeat but no opening sign. Does it repeat from here?"
  d8.[ c16] c[ d c d] c[ bfk] |
  f'8[ g] g16[ f efk d] c8 |
  \sourceStaff "54.3" c8[ bfk16 a] d4 c16[ d] |
  c16[ bfk a g] a4. |
  bfk8.[ a16] g8[ a bfk] |
  c8[ d16 efk] d[ c bfk a] g8 |
  a16[ c bfk a]
  \question "Source 54.3: this grace note is hard to read. Read as B flat. Is that right?"
  \acciaccatura bfk8 a16[ bfk a g]
  \question "Source 54.3: this grace note is hard to read. Read as A. Is that right?"
  \slashedGrace a8 g16[ fb] |
  \MyVolta "1."
  g16[ a bfk c] d4. \bar ":|." |
  \MyVoltaNext "2."
  \sourceStaff "54.4" g,4 c16[ d efk
  \question "Source 54.4: F has no sign here, just before a bar with F sharp. Written as F natural. Is that right?"
  f] g8 |
  \MyVoltaOff
  \bar "||"
}

azariHezar = \relative c'' {
  \sourceStaff "54.4"
  \question "Source 54.4: words, line 4, the least certain: “sevdâ gönül o gonca-dehândan” follows his spelling, but metre and rhyme suggest “sevdâ-yı gönül gonca-dehenden”. Which is right?"
  \question "Source 54.4: words, line 3: the “-ı” in “Âzâr-ı hezâr” isn't in the source. It was added for the metre. Is that right?"
  \question "Source 54.4: this section has a closing repeat but no opening sign. Does it repeat from here?"
  fb8.[ a16] g4. |
  a8[
  \question "Source 54.4: the note over one ledger line was read as B flat and not C. Is that right?"
  bfk] bfk16[ a] g[ fb]
  \question "Source 54.4: E flat next to F sharp is written as küçük mücenneb. Should it be bakiye, as in hicaz on D? Bar 3 has already been changed to that"
  efk8 |
  fb8[
  \question "Source 54.4: E flat next to F sharp is written as küçük mücenneb. Should it be bakiye, as in hicaz on D? Bar 3 has already been changed to that"
  efk16 d]
  \question "Source 54.4: this grace note is hard to read. Read as E flat, the faintest in the piece. Is that right?"
  \slashedGrace efk8 d16[
  \question "Source 54.4: the note over one ledger line was read as B flat and not C. Is that right?"
  bfk' a g] g[ fb] |
  fb16[
  \question "Source 54.4: E flat next to F sharp is written as küçük mücenneb. Should it be bakiye, as in hicaz on D? Bar 3 has already been changed to that"
  efk efk d] d4. |
  efk16[ d c b] c8[ d efk] |
  \sourceStaff "54.5"
  \question "Source 54.5: F has no sharp in this bar, but the parallel bar 6 has F sharp. Kept as F natural. Is that right?"
  f16[ g] a[
  \question "Source 54.5: the note over one ledger line was read as B flat and not C. Is that right?"
  bfk] a[ g f efk] d8 |
  a'8[ g16
  \question "Source 54.5: F has no sharp in this bar, but the parallel bar 7 has F sharp. Kept as F natural. Is that right?"
  f] a[ g f efk]
  \question "Source 54.5: this grace note is hard to read. Read as F. Is that right?"
  \slashedGrace f8 efk16[ d] |
  \MyVolta "1."
  d4 g,16[ a bfk c] d8 \bar ":|." |
  \MyVoltaNext "2."
  \question "Source 54.5: does this segno mean “return to the one in bar 9”? There is no end point"
  g,4-\MySegno #'(0 . 0) ~ g4. |
  \MyVoltaOff
  \bar ".|:-||"
}

aranagme = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "54.5" bfk4
    \question "Source 54.5: the low note was read as F natural. Is that right?"
    f a16[ bfk] |
    c16[ bfk a c] bfk4. |
    \sourceStaff "54.6" bfk16[ a bfk c d efk f g f efk] |
    d16[ c bfk c] d4. |
    d8[
    \question "Source 54.6: the note over one ledger line was read as B flat and not C. Is that right?"
    bfk'] bfk16[ a g f] efk[ d] |
    \TripletSixteen { efk16[ d efk] } \TripletSixteen { f[ efk f] } c4. |
    \TripletSixteen { f16[ e f] } \TripletSixteen { a[ g f] }
    \question "Source 54.6: the natural on the first E of the bar was carried to this one. Should it be E flat?"
    e[ d] c[ bfk] a[ g] |
    bfk16[ a g fb] g4. |
  }
}

barlinesForm = {
  % benBuyiVefa
  \repeat unfold 8 { s8*5 }
  % aldimBoyumun
  \repeat unfold 9 { s8*5 }
  % azariHezar
  \repeat unfold 9 { s8*5 }
  % aranagme
  \repeat unfold 8 { s8*5 }
}

breaksForm = {
  % benBuyiVefa
  \repeat unfold 2 { s8*5*4 \break }
  % aldimBoyumun
  s8*5*4 \break
  s8*5*5 \break
  % azariHezar
  s8*5*4 \break
  s8*5*5 \break
  % aranagme
  \repeat unfold 2 { s8*5*4 \break }
}

melodyForm = {
  \usul \TurkAksagi 5/8
  \key g \nihavend
  \benBuyiVefa \sectionBreak
  \aldimBoyumun \sectionBreak
  \azariHezar \sectionBreak
  \aranagme
}

poem = \markuplist {
  \vspace #1
  \fill-line {
    \column {
      "Ben bûy-i vefâ bekler iken sûy-i çemenden"
      "Aldım boyumun ölçüsünü serv-i semenden"
      "Âzâr-ı hezâr etse de vazgeçse de benden"
      "Geçmez yine sevdâ gönül o gonca-dehândan"
    }
    % His own spelling, in Greek letters
    \override #'(greek-font . "GFS DidotClassic") \column {
      "Πίρ πόιγ φεφά πεκλέρικαν σοῦ ἡ τσίμεντέν"
      "ἄλ τίμ πογιου μοῦν οῦλτσουσουνοῦ σερβή σεμεντέν"
      "αζάρ χεζάρ ήτσάτα βαζκιτσάτα πέν τέν"
      "κετσμέζ γινή σεβτά κιουνοῦλ ου κιόντζα τέχ ἀν τάν"
    }
  }
}

usulCreate = {
  %\TurkAksagiPatternOne
}

melodyFormMidi = {}

usulFormMidi = {}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\NihavendText \SarkiText}
  titleLC = \markup {\NihavendTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {"(Ben bûy-i vefâ bekler iken sûy-i çemenden – Σαρκή Ναβέντ)"}
  composername = \HaciArifBey
  composerdate = \HaciArifBeyDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \TurkAksagiText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book II, p. 54"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 25, 2026"}
}

\paper {
  ragged-last-bottom = ##t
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

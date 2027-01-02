\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

% The source writes the usul in 5/4, not 10/8.
aksakSemaiQuarters = { \time 5/4 }

partOne = \relative c'' {
  \sourceStaff "62.1" a4
  \question "Source 62.1: the head is midway between D and E. Written as D. Is that right?"
  d8 e8.[ d16] e16[ g] fb[ g] e4 c8 |
  d4 e8 c8[ d16 e] d16[ c bfc8] c16[ bfc c d] bfc[ c] |
  a4 g8 a[ bfc] c[ d] e[ fb] d |
  \sourceStaff "62.2" e8[ fb] a g8.[
  \question "Source 62.2: the sharp on the first F was taken to last to the end of the bar. Is this F sharp too?"
  fb16] fb8.[ e16] e4. |
}

partTwo = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "62.2" e4 a8 g8[ fb16 g] e8[ d16 e] c8.[ e16] d16[ e] |
    c8.[ e16] d16[ e] c8 d d8[ c16 bfc] c16[ bfc c d] bfc[ c] |
    a4 g8 a[ bfc c d] \sourceStaff "62.3" a'16[ g
    \question "Source 62.3: F has no sign. Written as F natural, because he marks F sharp elsewhere. Should it be sharp?"
    f e] d8 |
    c4 bfc8 e16[ d c bfc] bfc[ a bfc g]
    \alternative {
      % The source has e4, an eighth too long
      {
        a16[ bfc c d]
        \question "Source 62.3: this E is a quarter in the source, which makes the bar an eighth too long. Written as an eighth. Is that right?"
        e8 |
      }
      { a,4. | }
    }
  }
}

partThree = \relative c'' {
  \sourceStaff "62.3" a4 g'8 fb[ e] d8[ cb16 d]
  \question "Source 62.3: B is written as koma flat next to C sharp. It would be natural if the passage is rast on A. Which is right?"
  bfc4 bfc8 |
  % The high B is natural here: a hüseyni pentachord on E
  a8[
  \question "Source 62.3: B is written as koma flat next to C sharp. It would be natural if the passage is rast on A. Which is right?"
  bfc cb] d[ e fb g] a8.[
  \question "Source 62.3: the high note above one ledger line was read as B and not C, here and at the end of the bar. Is it B natural?"
  b16] g16[ b] |
  \sourceStaff "62.4" a8.[
  \question "Source 62.4: the high note above one ledger line was read as B and not C. Is it B natural?"
  b16] a16[ g] fb8.[ e16] e8.[ d16] g16[
  \question "Source 62.4: the sharp on the first F was taken to last to the end of the bar. Is this F sharp too?"
  fb e d] cb[
  \question "Source 62.4: B is written as koma flat next to C sharp. It would be natural if the passage is rast on A. Which is right?"
  bfc] |
  % The source has d4 at the end, an eighth too short
  cb16[
  \question "Source 62.4: B is written as koma flat next to C sharp. It would be natural if the passage is rast on A. Which is right?"
  bfc a8] a'16[ g] fb8.[ e16] e16[
  \question "Source 62.4: the sharp on the first F was taken to last to the end of the bar. Is this F sharp too?"
  fb e d]
  \question "Source 62.4: this D is a quarter in the source, which leaves the bar an eighth short. Written as a dotted quarter, as in bars 4 and 17. Is that right?"
  d4. |
}

partFour = \relative c'' {
  \sourceStaff "62.4" a4 fb'8 g8.[ d16] e8[
  \question "Source 62.4: the sharp on the first F was taken to last to the end of the bar. Is this F sharp too?"
  fb] g4 fb8 |
  g4 a8 a16[ g a
  \question "Source 62.4: the high note above one ledger line was read as B and not C. Is that right?"
  bfc] \sourceStaff "62.5" a[ g
  \question "Source 62.5: F has no sign in this bar. Written as F natural, because he marks F sharp elsewhere. Should it be sharp?"
  f e] f4. |
  fb4 e8
  \question "Source 62.5: the sharp on the first F was taken to last to the end of the bar. Is this F sharp too?"
  fb[ e fb g] a16[ g fb e] d8 |
  d4 c16[ bfc] a'[ g
  \question "Source 62.5: F has no sign in bars 17–21. Written as F natural, because he marks F sharp elsewhere. Should any be sharp?"
  f e] e[ d d c] d4. |
}

partFive = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "62.6" a4 e' e8.[ d16] c8[ d] e4 \Triplet { d8[ e f] } |
    g8.[ f16] e8.[ d16] c8.[ d16] e8.[ d16] \Triplet { d8[ c bfc] } c8.[ bfc16] |
    \Triplet { a8[ g a] } \Triplet { bfc[ a bfc] } \Triplet { c[ bfc c] }
    \Triplet { d[ c d] } \Triplet { e[ f g] } \Triplet { f[ e d] } |
    \sourceStaff "62.7" c8.[ bfc16] \Triplet { f'8[ e d] } c8.[ bfc16] bfc8.[ a16]
    \alternative {
      { a4 e' | }
      {
        a,4 \Triplet {
          \question "Source 62.7: G A B are plain eighths in the source. Written as a triplet, to fit the bar. Is that right?"
          { g8[ a bfc] }
        } |
      }
    }
  }
}

partSix = \relative c'' {
  \sourceStaff "62.7" c4. d8 e8.[ c16] d8.[ bfc16] \Triplet { c8[ bfc a] } \Triplet { g[ a bfc] } |
  c4. d8 e8.[ c16] d8.[ bfc16] c4 r |
  \sourceStaff "62.8" \Triplet { g'8[ fb efb] } \Triplet {
    \question "Source 62.8: the sharp on the first F and the flat on the first E were taken to last to the end of the bar. Is that right?"
    fb[ g a]
  } \Triplet { g[ fb efb] }
  \Triplet { d[ efb fb] } \Triplet { g[ fb efb] } \Triplet { efb[ d c] } |
  \Triplet { g'8[ fb efb] } \Triplet {
    \question "Source 62.8: the sharp on the first F and the flat on the first E were taken to last to the end of the bar. Is that right?"
    fb[ g a]
  } \Triplet { g[ fb efb] }
  \Triplet { d[ c bfc] } c4 \Triplet { g8[ a bfc] } |
  c4. d8 e8.[ c16] d8.[ bfc16] \Triplet { c8[ bfc a] } \Triplet { g[ a bfc] } |
  \sourceStaff "62.9" c4. d8 e8.[ c16] d8.[ bfc16] c4 \Triplet { c8[ d e] } |
  \question "Source 62.9: F has no sign. Written as F natural, because he marks F sharp elsewhere. Should it be sharp?"
  f4. e8 e8.[ d16] d8.[ c16] bfc8.[ a16] g4 |
  g8[
  \question "Source 62.9: F has no sign. Written as F natural, because he marks F sharp elsewhere. Should it be sharp?"
  f' e d] c8.[ bfc16] bfc8.[ a16] a4 r |
}

barlinesForm = { }

breaksForm = {
  % partOne, partTwo
  \repeat unfold 2 { s4*10 \break }
  s4*10 \break
  s4*5 s4*3 s4. s8*0 s4*2 \break
  % partThree, partFour
  \repeat unfold 4 { s4*10 \break }
  % partFive
  s4*12 \break
  s4*12 s4*2 \break
  % partSix
  \repeat unfold 4 { s4*12 \break }
}

melodyForm = {
  \aksakSemaiQuarters
  \key a \huseyni
  \bar ".|:"
  \partOne
  \partTwo \bar "||"
  \partThree \bar "||"
  \partFour \bar "||"
  \usul \SenginSemai 6/4
  % The source has no sign where this repeat opens
  \once \set Score.startRepeatBarType = "||"
  \partFive \bar "||"
  \partSix \bar "|."
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\HuseyniText \SazSemaisiText}
  titleLC = \markup {\HuseyniTextLC \SazSemaisiTextLC}
  formUC = \SazSemaisiText
  formLC = \SazSemaisiTextLC
  subtitleText = \markup {"(Σεμαϊ)"}
  composername = \KemaniTatyosEfendi
  composerdate = \KemaniTatyosEfendiDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \AksakSemaiText}
  tempopiece = \markup {""}
  musicsource = \markup {"Kereakoglow Collection, Book II, p. 62"}
  scribe = "Konstantinos Nikolaou Kereakoglow (1888–1974)"
  collection = "Kereakoglow Collection"
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {""}
}

\paper {
  ragged-last-bottom = ##f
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

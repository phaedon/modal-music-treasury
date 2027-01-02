\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

% Transcribed from a recording, with measurements of its pitches and onsets, and not from a page. So
% the places in the questions are times (minutes:seconds). It sounds a tone lower than written.
%
% The taksim has no usul. Note values follow the length of each note in the recording: a sixteenth
% is about 0.14 seconds. Each line is a phrase with a number of its own, and the time where it
% starts.

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn
measures={}

% The start of a phrase: its number, in place of a bar number, and its time in the recording
phrase =
#(define-music-function (number time) (index? string?)
   #{
     \bar "" \break
     \set Score.currentBarNumber = #number
     % Without this, the number is in parentheses, as for a bar that goes on.
     \once \set Score.measureStartNow = ##t
     <>^\markup \italic \fontsize #-2 #time
   #})

sectionOne = \relative c'' {
  \phrase #1 "0:00"
  \question "Source 0:00: a quick flick of the fingernail raises the end of many notes by about a tone. Written as a mordent everywhere; could be grace notes, or left out"
  f8[\prall
  \question "Source 0:00: the note values are approximate all through: there is no beat to measure them against, and some would fit another value as well"
  f8]
  f8[ f16\prall f8]\prall g16[
  \question "Source 0:01: A flat is 120 to 135 cents above G all through the recording, and E flat 120 to 130 above D. That's wider than the makam's küçük mücenneb flats (90), which are written here; could be bakiye flats"
  afk16
  g16 afk32 bfk32] afk16[ g16]\prall g4 \slashedGrace f8 g8
  \phrase #2 "0:03"
  \question "Source 0:03: the number of strokes in this tremolo, and how it speeds up, are approximate"
  {
    g,8[
    g'8] g,8[ g'8] g,8[ g'8] g,8[ g'8] g,16[ g'8 g,16] g'16[ g,16 g'16 g,16] \repeat tremolo 8 {
      g'16 g,
    } \repeat tremolo 2 { g'16 g, }
  }
  \question "Source 0:09: one clear D in the middle of the tremolo on G; could be a stray string"
  d'16[
  g8] \slashedGrace afk8 \repeat tremolo 6 { g16 g, }
  \phrase #3 "0:11"
  \question "Source 0:11: the upper note comes at the end of every G, and is A or B flat; could be a trill"
  {
    g'16[\prall
    g16\prall g16\prall g16]\prall g16[\prall g16\prall g16\prall g16]\prall g8[\prall
  }
  f8] f16[
  \question "Source 0:13: the string slides up to A flat, perhaps without a new stroke. The same in bars 4, 5, 11, 13, 24 and 51"
  {
    f16\glissando
    afk8]
  }
  afk8[ afk16\prall afk16]\prall afk16[\prall g16 g16 bfk8] bfk16[ afk16 g16 g16]\prall
  g16[\prall g16\prall g16]\prall
  \phrase #4 "0:16"
  f16[ f16\glissando afk16 g16] afk16[ f16 g32 bfk16 g32]
  \question "Source 0:17: very short; could be G"
  afk16[
  g16 f16 f16] efk16[ efk16 d16\prall c16] c8[ c16 c16]\prall c16[\prall c16\prall c16 c16]
  \question "Source 0:19: a sweep over the strings. Its notes can't be told apart, so it's a glissando. The same wherever there is one"
  {
    c16[\glissando
    bfk'16
  }
  bfk16]
  \phrase #5 "0:19"
  afk16[ g16 bfk32 afk16 g16]\prall g32[ f16\prall efk16 f16 g8]\prall f8[ f16\prall f16]\prall
  f16[\prall f16\prall f16\prall efk16] efk16[\glissando afk16 afk16 g16] bfk16[\prall afk16
  g16]\prall
  \phrase #6 "0:23"
  g8.[
  \question "Source 0:23: faint; could be noise"
  {
    \slashedGrace f8
    g8]
  }
  g8[ g8] g1:16~ g2.:16
  \phrase #7 "0:28"
  bfk16[ g16 f16 f16] efk16[ efk16 d16\prall c16]
  \question "Source 0:29: could be B flat"
  c32[
  bfk16 bfk32\prall afk16\prall afk16] g8[\prall g8] g8[ g16\prall g16]\prall g16[\prall g16
  g16\glissando bfk'16 bfk16]
  \phrase #8 "0:31"
  afk16[ afk16 g16\prall g16] f16[ g16 f16 g16] afk16[ g16 afk16\prall afk16]\prall g16[\prall
  g8] \slashedGrace f8 g2:16
  \phrase #9 "0:35"
  efk16[ g16 f16 g16]\prall g16[ f16 f16 efk16]\prall efk32[ d16\prall c16 c8] c8[ c16
  c16]\glissando bfk'16[ bfk16]
  \phrase #10 "0:37"
  afk16[ g16 afk32 bfk16 afk16] g16[\prall g8 g8] g2:16 afk32[ bfk16 afk16\prall afk16\prall g8]
  g16[\prall g16\prall g16] r2\fermata
}

sectionTwo = \relative c'' {
  \phrase #11 "0:43"
  c'16[
  \question "Source 0:43: about 430 cents above G, and a clear step below C. Written as B natural, a hint of Hicazkâr; could be a low C"
  {
    b16
    afk16 b16] b16[
  }
  afk16 g16 afk32 bfk32] afk16[ g16\prall f8] f16[\glissando afk16 g16 afk32 bfk32 afk16]
  \phrase #12 "0:45"
  g16[\prall g8 g8] g2.:16 g16[ g16\prall g16]\prall
  \phrase #13 "0:48"
  f16[ f32\glissando afk8 afk16] g8[ g16\prall g16]\prall g16[\prall g16\prall f8]
  f16[\glissando afk16 afk16 g16] f16[ f16 g16\prall
  \question "Source 0:51: these G's are hidden by the flicks above them; could be A flat"
  {
    g16\prall
    g16]\prall
  }
  \phrase #14 "0:51"
  f16[ f16\prall f16 efk16]\prall efk32[ d16\prall c16 d16 efk16]\prall efk16[\prall d8] r8
  \question "Source 0:53: between B flat and B natural, and very short. Written like the start of bar 11; could be B flat"
  b'16[
  afk32 g16\prall g8]\prall
  \phrase #15 "0:54"
  f16[\prall f16 efk16\prall efk16] d16[ d16\glissando g16 g16] f16[ efk16 f16\prall f16]
  efk16[\prall efk16\prall efk32]
  \phrase #16 "0:55"
  d8[ d16 d8]
  \question "Source 0:56: repeated on one string; a soft D an octave lower may alternate with it"
  d1:16~ d1:16
  \phrase #17 "1:01"
  bfk16[ d16 c16 d16]\prall d32[ c16\prall c16\prall c8] bfk16[\prall d32 c16 d16\prall
  d32]\prall c16[ d16
  \question "Source 1:03: could be only the flick at the end of the D"
  efk16
  c16]\prall c16[\prall c16 bfk8]
  \phrase #18 "1:04"
  efk16[ d16 efk16\prall efk16] d16[ c16 d16\prall d16] c16[ bfk16 c8]\prall bfk16[\prall
  bfk16\prall bfk16 afk16\prall afk8]
  \phrase #19 "1:06"
  g16[ afk16 bfk16 c16] d16[ efk16 f16 f16] efk16[ d16 d16\prall efk16] d16[\prall d16 c16\prall
  bfk16] c16[ d16\prall d32]
  \phrase #20 "1:08"
  c16[ c16\prall efk16 d16] efk16[ f16\prall f32 efk16 d16] efk16[\prall efk16 d16\prall d8]
  \slashedGrace c8 d8[ d8] d2:16
  \phrase #21 "1:12"
  bfk16[ d32 c16 d16\prall d32] c8[\prall bfk16\prall bfk32 afk16]\prall afk16[\prall f16 f8]
  f16[ f8
  \question "Source 1:14: F and E sound almost together; could be the resonance of the low F before"
  {
    \slashedGrace f'8
    efk16]
  }
  \phrase #22 "1:14"
  d16[ \slashedGrace c8 d16\prall d8] d8[\prall d16 d16]\prall d16[\prall d16\prall d16 efk16]
  efk16[\prall d8 d16\prall d8] r4\fermata
}

sectionThree = \relative c'' {
  \phrase #23 "1:18"
  f8[ f16 g8 g16] g2.:16 g16[\prall g16\prall g16\prall g16]\prall
  \phrase #24 "1:22"
  f16[ f8 f16]\glissando afk16[ afk16 afk16 g8] g16[\prall g16\prall g16\prall f16] f16[\prall
  f16\prall f16]\prall
  \phrase #25 "1:24"
  efk16[ efk16\prall efk16\prall d8] d16[\prall d32 c16 c16\prall c16\prall bfk8]
  \phrase #26 "1:26"
  d16[ c16 d16\prall d32 c16\prall c8] c2.:16 c16[\prall c16\prall c16]\prall
  \phrase #27 "1:29"
  bfk8[ f'16\prall f32 efk16]\prall efk16[ efk32 d16\prall d16\prall d16] c16[\prall c16\prall
  c16 bfk8] bfk16[\glissando d16 d16 c16]\prall bfk16[ c32 d16]
  \phrase #28 "1:31"
  afk16[ c16 bfk16
  \question "Source 1:32: weak; could be the end of the C before"
  d16]
  c16[ bfk16\prall bfk16\prall bfk16]\prall bfk32[ afk16 afk8\prall afk32] g16[ g8] r8
  \phrase #29 "1:34"
  efk'16[\prall efk32 d16\prall d16\prall d32] c16[\prall c32 bfk16 bfk16 afk16] afk32[
  g16\prall g8.]
  \phrase #30 "1:35"
  f'16[ f16 efk16 efk16] d16[\prall d32 c16 c32 bfk16]\prall bfk16[ afk16 afk32 g16\prall g8]
  g8[ g16 g16\glissando g'8]
  \phrase #31 "1:38"
  g8[ g16 g16]\prall g16[\prall f16 f16 afk8] afk16[ g8 g16\prall g16]\prall
  \phrase #32 "1:40"
  f16[ f16\prall f16 efk16] efk16[\prall efk16\prall d16 d16]\prall d16[\prall c16 c16\prall
  c16] bfk16[\prall bfk16\prall bfk16 afk16] afk16[
  \question "Source 1:42: could be G"
  afk16]
  f4
  \phrase #33 "1:43"
  efk'16[\prall efk16 d16 c16] d16[\prall bfk8\prall d16] c16[ d16\prall d16 c16]\prall
  c16[\prall c16\prall bfk16 bfk16] afk16[\prall afk8\prall f16] g16[ afk16\prall afk16\prall
  g8]
  \phrase #34 "1:46"
  c16[\prall c16 bfk16\prall bfk16]\prall bfk16[\prall afk16 bfk16 bfk16] afk16[\prall
  afk16\prall afk16 g16
  \question "Source 1:47: the strokes are equal and the high G is strong; could be a tremolo between the low and the high G"
  g8]
  g1:16~ g4:16 g16[\prall g32]\prall
  \phrase #35 "1:51"
  f8[
  \question "Source 1:51: faint, under the long low F; could be noise"
  {
    \slashedGrace afk'8
    f32
  }
  efk16\prall efk16] d16[\prall d16 c16\prall c32 bfk16]\prall bfk32[ afk16\prall afk16 g16]\prall
  \phrase #36 "1:53"
  g16[ g16\glissando d'16 d16] d16[ c16 bfk16 bfk16]\prall bfk16[\prall bfk16\prall bfk16\prall
  afk16]
  \question "Source 1:54: a low F sounds with this G; could be F alone, or both"
  g16[
  bfk16\prall bfk16\prall bfk16]\prall
  \phrase #37 "1:55"
  afk8[ afk16\prall afk16] g16[\prall g8 g8] g8[ g16\prall g16\prall
  \question "Source 1:57: fades into the silence, so the pitch isn't certain"
  g16]\prall
  r8
  \phrase #38 "1:57"
  \slashedGrace g8 f16[
  \question "Source 1:57: the G is weaker than the flick above it; could be A flat"
  {
    g16\prall
    g16\prall
  }
  f16] f16[ f8 f8]\glissando bfk16[ afk16 g16 afk16\prall afk16]
  \phrase #39 "1:59"
  g8[ g16 g8] g16[ g16\prall g16\prall g16]\prall g16[\prall g8 afk32 bfk16] afk16[\prall g8]
  r2\fermata
}

sectionFour = \relative c'' {
  \phrase #40 "2:04"
  c8[ c16 d8] d8[ d8] d16[ d8
  \question "Source 2:05: the low D comes in here. The order of the low and high strokes is approximate"
  {
    d,16]
    d'16[ d16 d16 d,16] d'16[ d,16 d'16] \repeat tremolo 8 { d,16 d' }
  }
  \phrase #41 "2:09"
  \question "Source 2:09: one low G under the tremolo; could be a stray string"
  g,16[
  d16 d'16 efk16] \repeat tremolo 4 { d16 d, } d'8[\prall d16 d16]\prall d16[\prall d16]\prall
  \phrase #42 "2:12"
  g16[ g32\prall f16 f16\prall efk16]\prall efk16[\prall d16 c16 d16]\prall d16[\prall d16\prall
  d16\prall efk16 c16]
  \phrase #43 "2:14"
  f16[\prall f16 efk16\prall efk16]\prall efk16[\prall efk16 d16 d16]\prall d16[\prall d16\prall
  efk16 c16] bfk'16[ g32 f16\prall f16\prall f16] efk16[\prall efk32 d16\prall d32]
  \phrase #44 "2:17"
  c16[ c8 c8] c16[ c8 c'16] bfk16[ bfk16
  \question "Source 2:18: about 200 cents above the G below it, so A natural and not A flat as elsewhere; could be A flat played high"
  {
    a16
    a16]\prall
  }
  g16[ g32 f16 f16 efk16]\prall efk16[ d16\prall c16 c16]
  \phrase #45 "2:19"
  efk16[ f16 efk16\prall efk16] d16[ c16 c32 afk'16 afk32] g16[ g16\prall g32\prall f16 f16]
  efk16[ efk16 d16 d16]\prall
  \phrase #46 "2:22"
  f16[ efk16 f16\prall f16] efk16[ d16 efk16\prall efk16 d16]\prall d4
  \phrase #47 "2:23"
  \question "Source 2:23: a faint click with a low C in it; could be noise"
  {
    \slashedGrace c8
    d16[
  }
  efk32] d1:16~ d4:16
  \phrase #48 "2:26"
  d16[\prall d16\prall d16\prall d16] c16[ d16\prall d16 c16]\prall c16[\prall c16 bfk16\prall
  \slashedGrace bfk8 afk16]\prall afk16[ g16\prall g8] g8[ g8] g16[ g16]
  \phrase #49 "2:29"
  g16[\glissando f'16 f16 efk16] d16[ efk16 efk16 d8]\prall d16[ d8 d8]\prall d16[\prall
  d16\prall d16\prall d16]\prall d16[ d16 efk16\prall efk16]\prall d8[ d8]\prall r4\fermata
}

sectionFive = \relative c'' {
  \phrase #50 "2:34"
  f8[ f16 g8] g2.:16 g32[\prall g16\prall g16\prall g16\prall g16]\prall g16[\prall g16]\prall
  \phrase #51 "2:38"
  f8[ f16\glissando afk16] afk16[ afk16 g16 g16]\prall g16[\prall g16\prall g16\prall f8]
  f16[\glissando afk16 afk16]
  \phrase #52 "2:40"
  g8[ g16\prall g16]\prall g16[\prall f8 \slashedGrace afk8 bfk16] afk16[ g16\prall g16\prall
  g16]\prall g32[ f16 g16\prall g16]\prall
  \phrase #53 "2:42"
  f16[ f16\prall f16\prall efk16] f16[\prall f32 efk16\prall efk16\prall efk32] d16[ d16\prall
  d16\prall c16] c16[\prall c16]\prall
  \phrase #54 "2:44"
  bfk8[ d16\prall d32 c16]\prall c8[ c8] c2:16
  \phrase #55 "2:46"
  bfk8[ efk32 d16 efk16] c16[ d16\prall d16\prall c16] bfk16[ c16\prall c32 bfk16\prall
  bfk16]\prall bfk16[ afk16\prall afk16
  \question "Source 2:48: weak; could be A flat sliding down"
  g16]
  f4
  \phrase #56 "2:49"
  \question "Source 2:49: hidden by the E flat above it; could be only E flat"
  c'16[\prall
  bfk32 afk16 c16 d32] c16[ d16 efk16\prall efk16] d16[ c16 d16 bfk16] c16[\prall c16\prall
  bfk16\prall bfk16]\prall bfk16[ afk16\prall afk16 g16]
  \phrase #57 "2:51"
  f16[ g16 afk32 bfk16 afk32] g8[ bfk32 afk16 bfk32]
  \question "Source 2:52: weaker than the B flats around it; could be only a flick"
  c32[
  bfk16 afk16 bfk16 afk16] g16[\prall g8 g8] g8[ g8] g16[ g16\glissando g'8]
  \phrase #58 "2:54"
  g16[\prall g8\prall f16]\prall f16[ efk16\prall efk16 d16]\prall d32[ c16 bfk16 bfk16\prall
  afk16]\prall afk16[ g8]\prall
  \phrase #59 "2:56"
  bfk16[ afk16 bfk16 c16] c16[\prall c16\prall bfk16 afk16] bfk16[\prall bfk16 afk16
  afk16]\prall afk16[\prall afk16\prall g32\prall g8] g2\fermata
}

barlinesForm = { }

melodyForm = {
  \key g \kurdilihicazkar
  \omit Staff.TimeSignature
  \cadenzaOn
  \sectionOne
  \sectionTwo
  \sectionThree
  \sectionFour
  \sectionFive
  \cadenzaOff \bar "|."
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\KurdiliHicazkarText \TaksimText}
  titleLC = \markup {\KurdiliHicazkarTextLC \TaksimTextLC}
  formUC = \TaksimText
  formLC = \TaksimTextLC
  subtitleText = \markup {""}
  composername = \KanuniHaciArifBey
  composerdate = \KanuniHaciArifBeyDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \SerbestText}
  tempopiece = \markup {""}
  musicsource = \markup {"Recording: Archives de la musique turque, disc 1, no. 9"}
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {""}
}

\paper {
  ragged-last-bottom = ##t
}

\book {
  \score {
    \new Staff <<
      \new Voice = "melodyForm" { \StaffOverrides \melodyForm }
    >>
    \layout {
    }
  }
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

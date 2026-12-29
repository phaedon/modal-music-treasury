\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulbreak=\breakUsulOff
SectionBreak=\breakSectionOn
measures={}

% Source page 1
haneone = \relative c'' {
  \Hane "I." ""
  \tempo \markup \normal-text \italic "Gayet ağır" 8 = 108
  d32[(\f efb d c) d( efb d c)] d8-. c32[( bfc a16 bfc c]) d8-.[ g-.] g16[( fb efb d] c8) |
  c4( bfc8) a16[( bfc c d)] bfc[( c32 bfc) a16( bfc32 a)] g4 r8 |
  % The source has no dot after the d, which leaves the bar a sixteenth note short.
  a32[\(( bfc) a16 bfc c d a]\) d8.[(\> efb16])\! r fb16[(\> g32 fb efb16)]\! r a[(\> bfk32 a g16]) fb8-.\! |
  g8-.[ a-. bfk-.] c32[( bfk a bfk a16 g)] a32[( g fb g fb16 efb)] d4 r8 |
}

teslim = \relative c'' {
  \CustomSegno "Teslim" ""
  r16 d16[(\p efb d e a)] efb8-.[ d16( efb] fb16[ g a bfk32 c]) bfk16[( a g fb] efb8-.) |
  d16[( c bfc c]) d8-. a-.[ d-.] \tuplet 3/2 { efb16[ d c } \tuplet 3/2 { d c bfc] } c4 r8 |
  a16[(\mf bfc c) a( bfc c] d[ efb fb g)] a16-.[ a32( bfk a g fb efb)] d16-.[ d32( efb d c bfc a] g8) |
  \tuplet 3/2 { bfc16[(\< c d } \tuplet 3/2 { efb fb g])\! } g32[(\> fb efb d)]
  c8.[( bfc16)] bfc16[( a32 bfc) c16( bfc32 a)] a4\! r8 |
}

hanetwo = \relative c'' {
  \Hane "II." ""
  r8 a16[(\p bfk)] a[( bfk)] a8[ g] r8 g16[( a)] g8[ f efb] |
  d8[ efb d] a'4~ a32[ bfk a g f g f efb] d4 r8 |
  d16[(\mf\< efb f g] a[ bfc])\! c8[( bfc16 a)] bfc8[( c)] d8[(\> efb16 d] c8-.)\! |
  f8[\> efc d]\! a'8--[ a32( g f16)] f16[( g) g32( f efc\< d)] efc4( d8)\!-\MySegno #'(-0.0 . -0.0) |
}

hanethree = \relative c'' {
  \Hane "III." ""
  g16.[(\f b32) ab16( b)] ab[( b)] cb16[(\> d32 cb b16)]\! r e16[(\> f32 e d16)]\! r d16[(\> e32 d) cb16( d32 cb)] b8-.\! |
  % The source has no rest after the staccato d, which leaves the bar an eighth note short.
  g'32[( f e16) f32( e d16) e32( d cb16)] d8-. r cb8[ d] e16[( f32 e d16 cb] b8-.) |
  d16[(\p efb d cb] b[ a)] b8[(\> cb] d[ efb16])\! r16 fb16[( g) fb( g)] fb[( efb)] |
  fb8-.[\f g-. a-.] c32[( bfk a bfk a16 g)] a32[( g fb g fb16 efb)] d4 r8-\MySegno #'(-0.0 . -0.0) |
}

hanefour = \relative c'' {
  \Hane "IV." ""
  \tempo \markup \concat {
    \normal-text \italic "Yürük " \small \rhythm { 8.~ 8 } \normal-text " = 72"
  }
  \repeat volta 2 {
    a8.~\mf a8~ a8[ c d16] |
    e8.~ e8~ e~ e\noBeam a,16 |
    g'8[( fb16 g8)] a8--[ g16( fb e)] |
    fb16[( g a b c] b[ a g fb e)] |
    d8-.[ e16( d e)] c16[ d e8 a,16] |
    d8-.[ e16( d e)] c16[ d c8 bfc16]\> |
    a8-.[ c16( bfc a)] a[ g fb8 g16] |
    a8.~ a8\p r8 r r16 |
  }
  r8 cb16[\p\> d8] d16[( cb) d( cb bfb)]\! |
  r8 cb16[\> d8] d16[( cb) d( cb bfb)]\! |
  f'16[( e) f( e d)] d[( cb bfb a bfb)] |
  cb8.~ cb8 r8 r r16 |
  f16[( e) g( f e)] d[( cb bfb a cb)] |
  bfb8.~ bfb8 a8~ a8. |
  gb8.~ gb8~ gb8[ a gb16] |
  f8-.[ gb16( a gb)] a8[( bfb16 cb8)] |
  bfb8[( cb16 d8)] cb16[( d e d cb)] |
  bfb16[( a) cb( bfb a)] a[ g fb8 g16] |
  a8.~ a8~ a~ a8. |
  e8.~ e8~ e~ e8. |
  d16[(\f e fb g a)] bfc[( c d c bfc)] |
  a8-.[ f'16( e d)] c[ d e8 a,16] |
  a16[( bfc c d e] fb[ g a8)] a,16-.( |
  d8)[ efb16( d c)] bfc[ c d8 a16] |
  d16[( fb efb d c)] bfc[ c d8 a16] |
  bfc8.~ bfc8 c8~ c8.-\MySegno #'(-0.0 . -0.0) |
}

BarlinesForm = { }

TwoBars = { s4*10 \break }
TheBreaks = {
  \autoLineBreaksOff
  \repeat unfold 8 \TwoBars
  \repeat unfold 5 { s16*40 \break }
  \repeat unfold 2 { s16*30 \break }
}

MelodyForm = {
  \AksakSemai
  \key a \karcigar
  \haneone \bar "||"
  \teslim \bar "|."
  \hanetwo \bar "||"
  \hanethree \bar "||"
  \CurcunaSixteen
  \hanefour \bar "|."
}

LyricsOne={\new Lyrics \lyricsto "MelodyForm" { _ }}

LyricsTwo={\new Lyrics \lyricsto "MelodyForm" { _ }}

LyricsThree={\new Lyrics \lyricsto "MelodyForm" { _ }}

LyricsPrint = \markup { }

usulcreate = { }

MelodyFormMidi = { }

UsulFormMidi = { }

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\KarcigarText \SazSemaisiText}
  titleLC = \markup {\KarcigarTextLC \SazSemaisiTextLC}
  formUC = \SazSemaisiText
  formLC = \SazSemaisiTextLC
  subtitleText = \markup {""}
  composername = \HasanFeritAlnar
  composerdate = \HasanFeritAlnarDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \AksakSemaiText}
  tempopiece = \markup {""}
  musicsource = \markup {"Source: Cüneyt Kosal"}
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 28, 2026"}
}

\paper {
  ragged-last-bottom = ##f %t is default
  %system-system-spacing.padding = #1 % default
  %system-system-spacing.basic-distance = #12 % default
  system-system-spacing.basic-distance = #14
  score-system-spacing =
  #'((basic-distance . 12)
     (minimum-distance . 6)
     (padding . 1)
     (stretchability . 12))%}
}

\book {
  \score {
    <<
      \new Staff <<
        \new Voice = "BarlinesForm" <<
          \BarlinesForm
        >>
        \new Voice = "BreaksForm" <<
          \TheBreaks
        >>
        \new Voice = "MelodyForm" \transpose d d <<
          \StaffOverrides \MelodyForm
        >>
        \LyricsOne \LyricsTwo \LyricsThree
      >>
      %\new DrumStaff << \kudumstaff \UsulForm >>
    >>
    \layout {
    }
  }
  %{  \LyricsPrint%}
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

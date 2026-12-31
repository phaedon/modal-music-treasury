\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulbreak=\breakUsulOff
SectionBreak=\breakSectionOn
measures={}

% Between \saz and \soz the instruments play alone, so the notes take no words.
% \saz goes after the note that carries the last syllable.
% When a passage runs on to the next line, "(SAZ)" isn't repeated there.
% The source slurs only its grace notes: \melisma and \melismaEnd hold a syllable without one.
saz = {
  \melisma
  \SpanTextUp "(SAZ)"
  \once \override TextSpanner.bound-details.left-broken.text = ##f
}
soz = \melismaEnd

buGece = \relative c'' {
  % Source page 1
  \tempo 4 = 132
  \repeat volta 2 {
    % The voice rests while the instruments play the A.
    << { \voiceOne r4 \oneVoice } \new Voice { \voiceTwo a4 } >>
    d8[ d] a4 \saz a8-.[\startTextSpan a-. a-.]\stopTextSpan |
    \soz bfc8[ \melisma c] \melismaEnd d[ d] d[ \melisma e] \melismaEnd d[ \melisma c] bfc |
    a8. g16 \melismaEnd c8[ d] d4 \saz g8.\startTextSpan fb16 efb d |
    d4\stopTextSpan \soz g8[ g16 \melisma fb] \melismaEnd
    efb8[ \melisma \acciaccatura fb8 efb16 d] d4 efb16 d |
    d4 \melismaEnd c8[ d] d4
  }
  \alternative {
    { \saz c8.\startTextSpan bfc16 bfc a\stopTextSpan | }
    { \saz d16\startTextSpan efb fb g fb a | }
  }
}

felekden = \relative c'' {
  \CustomSegno "" ""
  \repeat volta 2 {
    g'4\stopTextSpan \soz fb8[ g] g[ \melisma fb] efb[ d] c |
    \melismaEnd d4 efb8[ \acciaccatura fb8 efb16 \melisma d] \melismaEnd
    d16[ \melisma c c bfc] \melismaEnd c8. \saz g'16\startTextSpan fb g |
    a4\stopTextSpan \soz g8[ a] a4 \melisma c16[ bfk a g] f[ efc] |
    efb8.[ d16] \melismaEnd g8[ g16 \melisma efc] \melismaEnd
    efc8.[ \melisma d16] d8[ \acciaccatura fb8 efb16 d] c[ bfc] |
  }
  \alternative {
    { c8.[ bfc16] \melismaEnd d8[ d] a4 \saz d16\startTextSpan efb fb g fb a\stopTextSpan | }
    {
      \soz \melisma c,8.[ bfc16] \melismaEnd d8[ d] a4 \saz g'4\startTextSpan f16 a |
      \bar "||"
    }
  }
}

denize = \relative c'' {
  g'4\stopTextSpan \soz f8[ g] g[ \melisma f] \melismaEnd g16[ \melisma f efc d] efc8 |
  \melismaEnd f8[ \melisma g] \melismaEnd a[ \melisma f] \melismaEnd
  \tuplet 3/2 { g16[ \melisma f efc } efc d] \melismaEnd d8. \saz g16\startTextSpan fb g |
  a4\stopTextSpan \soz g8[ a] a4 \saz a16.[\startTextSpan bfk32 a16 bfk] a[ g] |
  g16.[ fb32 g8]\stopTextSpan \soz fb8[ g] g4 \saz g16.[\startTextSpan afk32 g16 afk] g[ fb] |
  f16.[ efc32 f8]\stopTextSpan \soz g8[ g] d4
  \saz d16[\startTextSpan efb fb g] fb[ a]\stopTextSpan-\MySegno #'(-0.0 . -0.0) |
  \bar "|."
}

BarlinesForm = {
  % buGece
  \repeat unfold 5 { \AksakBars }
  s8*3
  % felekden
  \repeat unfold 6 { \AksakBars }
  % denize
  \repeat unfold 5 { \AksakBars }
}

TheBreaks = {
  % buGece
  \repeat unfold 2 { s8*9*2 \break }
  s8*9 \noBreak s8*3 \break
  % felekden
  \repeat unfold 3 { s8*9*2 \break }
  % denize
  s8*9*2 \break
  s8*9*3 \break
}

MelodyForm = {
  \Aksak
  \key a \karcigar
  \buGece \SectionBreak
  \felekden \SectionBreak
  \denize
}

lyricsOne={
  \new Lyrics \lyricsto "MelodyForm" {
    % buGece
    Bu ge -- ce çam -- lar -- da kal -- sak __ ne o -- lur
    ne o -- lur __ ne o -- lur
    % felekden
    Fe -- lek -- den __ bir ge -- ce çal -- sak ne o -- lur __
    ne o -- lur __ ne o -- lur
    ne o -- lur
    % denize
    De -- ni -- ze meh -- tâ -- ba dal -- sak ne o -- lur
    ne o -- lur ne o -- lur
  }
}

lyricsTwo={\new Lyrics \lyricsto "MelodyForm" { _ }}

lyricsThree={\new Lyrics \lyricsto "MelodyForm" { _ }}

LyricsPrint = \markuplist {
  \vspace #1
  \line {
    \pad-to-box #'(0 . 58) #'(0 . 0)
    \column {
      "Bu gece çamlarda kalsak ne olur"
      "Felekden bir gece çalsak ne olur"
      "Denize, mehtâba dalsak ne olur"
      "Felekden bir gece çalsak ne olur"
      \vspace #1
    }
  }
}

usulcreate = {
  %\AksakPatternOne
}

MelodyFormMidi = {}

UsulFormMidi = {}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\KarcigarText \SarkiText}
  titleLC = \markup {\KarcigarTextLC \SarkiTextLC}
  formUC = \SarkiText
  formLC = \SarkiTextLC
  subtitleText = \markup {(Bu gece çamlarda kalsak ne olur)}
  composername = \ArtakiCandan
  composerdate = \ArtakiCandanDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {\concat {\SozText \AvramNaumEfendi} \AvramNaumEfendiDATE}
  usulname = \markup {\UsuluText \AksakText}
  tempopiece = \markup {""}
  musicsource = \markup {"TRT Müzik Dairesi Yayınları, TSM Repertuar No: 2495"}
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 24, 2026"}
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
        \lyricsOne \lyricsTwo \lyricsThree
      >>
      %\new DrumStaff << \kudumStaff \UsulForm >>
    >>
    \layout {
      \context {
        \Lyrics
        \override LyricSpace.minimum-distance = #0.9
        \override LyricHyphen.minimum-distance = #0.6
      }
    }
  }
  \LyricsPrint
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

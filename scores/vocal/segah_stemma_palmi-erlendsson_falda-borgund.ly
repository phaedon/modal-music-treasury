\version "2.26.0"

\include "lib/makam-includes.ily"

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

% The source is written a fifth lower, ending on E flat. Its signs became:
% D = A sharp bakiye, E flat = B koma flat, F with a reversed flat = C,
% G with a reversed flat = D, A flat = E koma flat.
%
% The source has no time signature; the 6/4 is editorial. The last bar is three eighths
% longer, for the held final note. Its time signature is only for the bar check, and
% doesn't print.

faldaBorgund = \relative c'' {
  % Source page 1
  \time 6/4
  \tempo 4 = 77
  d4 d8 d4 d8 d4 c8 bfc4. |
  \question "All the A sharps here and in bar 4: read as bakiye, segâh's leading note, because the source has a semitone below the final. Is that the right size?"
  ab8[( bfc) c] c8[( bfc) bfc16( ab)] ab4( bfc8) bfc4( c8) |
  d8.[ d16(
  \question "Source 1.2: E koma flat, a perfect fourth above the final, as in the source. But the source's step up from D is narrower, about 150 cents against 181 here. Should it be lower?"
  efc8)] d4 d8 d4 c8 bfc4. \breathe |
  \once \omit Staff.TimeSignature
  \time 15/8
  ab8[( bfc) c] c8[( bfc) bfc16( ab)] bfc8[( c) ab16( bfc~] bfc2.) |
  \bar "|."
}

BarlinesForm = { }

TheBreaks = {
  s8*24 \break
  s8*27
}

MelodyForm = {
  \key bfc \segah
  \faldaBorgund
}

LyricsOne = \new Lyrics \lyricsto "MelodyForm" {
  \lyricmode {
    Fald -- a -- borg -- und beið ei hjá
    bár -- u torg -- i __ leng -- ur. __
    Hjúp -- uð __ sorg -- ar hregg -- i þá
    heim til borg -- ar __ geng -- ur. __
  }
}

LyricsPrint = \markuplist {
  \vspace #2
  \line {
    \pad-to-box #'(0 . 58) #'(0 . 0)
    \column {
      \bold "Úr Hjálmarskviðu"
      \vspace #0.3
      "Svona orðum svifar þá"
      "silkiborða Nanna:"
      "„Varla forða feigum má,"
      "forlög skorðuð banna."
      \vspace #1
      "Sýnir herða-bilið breitt,"
      "burði að sverða reiki,"
      "en gæfan verður ætíð eitt"
      "annað ferðugleiki."
      \vspace #1
      "Fenginn tapast blíðu blær"
      "böls að hrapar sægur,"
      "enginn knapi flúið fær"
      "feigðar skapadægur."
    }
    \column {
      \bold " "
      \vspace #0.3
      "Þótt ég hrjáist megnum móð"
      "mun ei tjá að harma.“"
      "Svifu þá af sverða rjóð"
      "sólir bláu hvarma."
      \vspace #1
      "Falda-borgund beið ei hjá"
      "báru torgi lengur."
      "Hjúpuð sorga hreggi þá"
      "heim til borgar gengur."
      \vspace #1
      "Hetjan, frá sem fríðri trað"
      "Freyju láar daga,"
      "sína knáa seggi bað"
      "seglin þá upp draga."
    }
  }
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\SegahText \StemmaText}
  titleLC = \markup {\SegahTextLC \StemmaTextLC}
  formUC = \StemmaText
  formLC = \StemmaTextLC
  subtitleText = \markup {"(Falda-borgund beið ei hjá)"}
  composername = \PalmiErlendsson
  composerfield = \markup {\MuzikText \composername}
  poetname = \markup {\GufteText \SigurdurBjarnason}
  usulname = \markup {""}
  tempopiece = \markup {"Ferskeytt, hringhent. Sung by Anna Halldóra Bjarnadóttir"}
  musicsource = \markup {
    \column {
      \line { \italic "Segulbönd Iðunnar," "ed. Rósa Þorsteinsdóttir" }
      "(Reykjavík, 2018), no. 205, p. 49"
      \line { "Recording:" \with-url "https://www.rimur.is/ferskeytt5" "rimur.is/ferskeytt5" }
    }
  }
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"December 28, 2026"}
}

\paper {
  ragged-last-bottom = ##t
  system-system-spacing.basic-distance = #16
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
        \new Voice = "MelodyForm" <<
          \StaffOverrides \MelodyForm
        >>
        \LyricsOne
      >>
    >>
    \layout {
    }
  }
  \LyricsPrint
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

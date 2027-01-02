\version "2.26.0"

\include "lib/makam-includes.ily"

% The source is written from right to left, without barlines inside the sections. Each bar here
% is one cycle of Düyek.

%%%%%%%%%%%%%%%%%%%% Score %%%%%%%%%%%%%%%%%%%%

usulBreak=\breakUsulOff
sectionBreak=\breakSectionOn

% The name of a section, in both alphabets
sectionName =
#(define-music-function (latin ottoman) (markup? markup?)
   #{
     \markAtClef #'(2 . 1) \markup \raise #4.5 {
       \italic #latin
       \hspace #1
       \override #'(font-name . "Dragomuse Rika") \fontsize #3 #ottoman
     }
   #})

% Source page 1
serhane = \relative c'' {
  \sectionName \SerhaneText "سرخانه"
  \repeat volta 2 {
    \sourceStaff "1.1" d2 c4
    \question "The source has no accidentals at all. Every B is written as B koma flat, from the makam’s key signature. Should any be natural, such as the high B in bar 53?"
    bfc |
    d2 d |
    \question "The source has no accidentals at all. Every F is written as F sharp bakiye, from the makam’s key signature. Should some be F natural (acem), above all where the melody descends, as in bars 19, 27, 41, 42, 58 and 59?"
    fb4 e fb g |
    d4. e8 d2 |
    bfc4 c d e |
    d4 d c bfc |
    c4. bfc8 bfc4 a |
  }
  \alternative {
    { a4 bfc c d | }
    { a2 a4 a | }
  }
}

mulazime = \relative c'' {
  \sectionName \MulazimeText "ملازمه"
  \repeat volta 2 {
    \sourceStaff "1.1" c4 bfc c a |
    \sourceStaff "1.2" bfc2 bfc8 a g4 |
    bfc8[ c] d4 c bfc |
    d2
    \question "Source 1.2: this note head is filled with ink. Written as a half note, because the bar needs it. Is that right?"
    d |
    d4 d8[ d] d4 fb |
    e4 d c bfc |
    c4. bfc8 bfc a g4 |
  }
  \alternative {
    {
      \question "Source 1.2: the source has no arc over this first ending, unlike the one in the Serhâne. Is it a first ending?"
      { a4 bfc c d } |
    }
    { a2 a4 a | }
  }
}

sectionThree = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "1.2"
    \question "Source 1.2: no name was found for this section. Is it the second hâne?"
    fb4. e8 d4 c8 d |
    e4. d8 c bfc c4 |
    d4. c8 bfc4 a |
    bfc2 bfc8 a g4 |
    bfc8[ c]
    \question "Source 1.2: this note sits between D and E. Written as D, as in the third bar of the Mülâzime. Is it E?"
    d4 c bfc |
    c2 c |
    fb4 e fb g |
    d2 d4 e |
    \sourceStaff "1.3" fb4. e8 d4 c |
    e4. d8 c4 bfc |
    d4. c8 bfc4 a |
    bfc2 bfc8 a g4 |
    d'4 d8[ d] d4 fb |
    e4 d c bfc |
    c4.
    \question "Source 1.3: there is a stray dot by this B. Could the rhythm be different here?"
    bfc8 bfc4 a |
  }
  \alternative {
    { a4 bfc c d | }
    {
      a2 a4
      \question "Source 1.3: after this section, and after the next one, there is a stroke over a sign like the numeral ۸ (8). Does it mean a return to the Mülâzime, or eight cycles of the usul?"
      a |
    }
  }
}

sectionFour = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "1.3" g4 a g a |
    fb8[ g] a[ bfc] a2 |
    bfc8[ c] d4 bfc8 c d4 |
    bfc8[ c] d[ e] d2 |
    d4 d8[ d] d4 a' |
    g2 fb4. e8 |
    fb4. e8 d4 c |
    d2 d |
  }
}

sectionFive = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "1.3" d4 d8[ d] d4 g |
    \sourceStaff "1.4" fb4 e d2 |
    c4. bfc8 c4 a |
    bfc2 bfc8 a g4 |
    d'4 d8[ d] d4 fb |
    e4 d c bfc |
    c4. bfc8 bfc a g4 |
  }
  \alternative {
    { a4 bfc c d | }
    { a2 a4 a | }
  }
}

sectionSix = \relative c'' {
  \sectionName \HaneText "خانه"
  \repeat volta 2 {
    \sourceStaff "1.4"
    \question "Source 1.4: the heading over this section is mostly faded, and so is a long word inside the staff. Only “hâne” could be guessed. Is it the third hâne?"
    a'4. bfc8 a4 g |
    fb4 e fb fb8 e |
    d4 e8[ d] e4 c |
  }
  \alternative {
    { d4 e fb g | }
    { d2 d4 d | }
  }
}

sectionSeven = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "1.4" fb4. e8 d4 c |
    fb4. e8 d4 c |
    \question "Source 1.4: both of the next two bars come before the repeat sign. Is the first one a first ending, and the second one the second ending?"
    { d4 e fb g } |
    e2 e4 e |
  }
}

sectionEight = \relative c'' {
  \repeat volta 2 {
    \sourceStaff "1.4" d4 d8[ d] d4 a' |
    \sourceStaff "1.5"
    \question "Source 1.5: this note head is small and broken. Written as a half note, because the bar needs it. Is that right?"
    g2 fb4 e |
    fb4. e8 d4 c |
  }
  \alternative {
    {
      \question "Source 1.5: these four notes are crowded into the repeat sign. Are they right?"
      { d4 e fb g } |
    }
    { d2 d | }
  }
}

sectionNine = \relative c'' {
  \sectionName \HaneText "خانه"
  \repeat volta 2 {
    \sourceStaff "1.5"
    \question "Source 1.5: the heading over this section is mostly faded. Only “hâne” could be guessed. Before it are three more of the signs like ۸. Is it the fourth hâne?"
    d2 a'4 a |
    g4 g fb fb |
    e4 e d d |
    c8[ d] c[ bfc] a4 g |
    a4 bfc c d |
  }
  \alternative {
    {
      bfc4 c bfc c |
      d2 d |
      e8[ fb] e[ fb] d2 |
    }
    {
      e4. d8 c4 bfc |
      a4 c8[ bfc] bfc a g4 |
      a2
      \question "Source 1.5: after this note there is a sign for the next one, on C, which is how the Mülâzime begins. Does the piece end with the Mülâzime?"
      a |
    }
  }
  \bar "|."
}

barlinesForm = { }

breaksForm = {
  % serhane, mulazime
  \repeat unfold 2 { s1*4 \break s1*5 \break }
  % sectionThree
  \repeat unfold 3 { s1*4 \break }
  s1*5 \pageBreak
  % sectionFour
  \repeat unfold 2 { s1*4 \break }
  % sectionFive
  s1*4 \break
  s1*5 \break
  % sectionSix
  s1*5 \break
  % sectionSeven
  s1*4 \break
  % sectionEight
  s1*5 \pageBreak
  % sectionNine
  \repeat unfold 2 { s1*4 \break }
}

melodyForm = {
  \usul \Duyek 4/4
  \key a \neva
  \serhane \sectionBreak
  \mulazime \sectionBreak
  \sectionThree \sectionBreak
  \sectionFour \sectionBreak
  \sectionFive \sectionBreak
  \sectionSix \sectionBreak
  \sectionSeven \sectionBreak
  \sectionEight \sectionBreak
  \sectionNine
}

% Verses in the margin over the music. They aren't the words of this piece. A fourth couplet is
% mostly unreadable.
marginVerses = \markuplist {
  \vspace #1
  \italic "Also on the source page:"
  \vspace #0.5
  \OttomanVerses {
    \OttomanVerse "Fasl-ı Nevâ (heading in the margin)" "فصل نوا"
    \OttomanVerse "Usûleş Düyek (under the title)" "اصولش دويك"
  }
  \vspace #1
  \italic "Verses in the margin, not sung to this piece:"
  \vspace #0.5
  \OttomanVerses {
    \OttomanVerse "Olmaya bundan özge müşkil dem (?)" "اوليه بوندن اوزكه مشكل دم"
    \OttomanVerse "Ki anda yârinden ayrıla âdem (?)" "كه آنده يارندن آيرله آدم"
    \vspace #0.3
    \OttomanVerse "Firkat-i dôst âfet-i dil-est" "فرقة دوست آفت دل است"
    \OttomanVerse "Hasret-i dôst zehr-i kātil-est" "حسرت دوست زهر قاتل است"
    \vspace #0.3
    \OttomanVerse "Sohbet-i yârân ganîmet dân ki nakd-i zindegî hâssa (?)" "صحبت ياران غنيمت دان كه نقد زندكى خاصه"
    \OttomanVerse "Ez behr-i nisâr-ı sohbet-i yârân hoş-est (?)" "از بهر نثار صحبت ياران خوش است"
  }
}

%%%%%%%%%%%%%%%%%%%% HEADER %%%%%%%%%%%%%%%%%%%%

\header {
  titleUC = \markup {\NevaText \PesrevText}
  titleLC = \markup {\NevaTextLC \PesrevTextLC}
  formUC = \PesrevText
  formLC = \PesrevTextLC
  subtitleText = \markup {"(Pîşrev-i Bâyezîd der makâm-ı Nevâ)"}
  subtitleOttoman = "پيشرو بايزيد در مقام نوا"
  composername = \Bayezid
  composerdate = \BayezidDATE
  composerfield = \markup {\MuzikText \composername \composerdate}
  poetname = \markup {""}
  usulname = \markup {\UsuluText \DuyekText}
  tempopiece = \markup {""}
  musicsource = \markup {"Ali Ufkî, Mecmûa-i Sâz ü Söz (British Library, Sloane 3114), f. 50b"}
  % Where to find it. These two aren't printed.
  sourcelink = "https://github.com/user-attachments/files/37095425/aliufki_neva_p1.PDF.pdf"
  sourcefile = "aliufki_neva_p1.PDF.pdf"
  scribe = \AliUfkiBey
  dedication = \markup {""}
  subsubtitle = \markup {""}
  datecreated = \markup {"January 2, 2027"}
}

\paper {
  % The sections fill the pages unevenly, so keep the staves equally far apart on all of them.
  ragged-bottom = ##t
  ragged-last-bottom = ##t
}

\book {
  \score {
    <<
      \new Staff <<
        \new Voice = "barlinesForm" \barlinesForm
        \new Voice = "breaksForm" \breaksForm
        \new Voice = "melodyForm" <<
          \StaffOverrides
          \melodyForm
        >>
      >>
    >>
    \layout {
    }
  }
  \marginVerses
}

%%%%%%%%%%%%%%%%%%%%% END %%%%%%%%%%%%%%%%%%%%%%%

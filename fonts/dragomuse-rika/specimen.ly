%% The picture of the font in README.md. After changing this, make the picture again: see there.

\version "2.26.0"

\include "lib/fonts.ily"

#(define-markup-command (rika layout props size text) (number? markup?)
   (interpret-markup layout props
     #{ \markup \override #'(font-name . "Dragomuse Rika") \abs-fontsize #size #text #}))

#(define-markup-command (rika-bold layout props size text) (number? markup?)
   (interpret-markup layout props
     #{ \markup \override #'(font-name . "Dragomuse Rika Bold") \abs-fontsize #size #text #}))

#(define-markup-command (label layout props text) (markup?)
   (interpret-markup layout props
     #{ \markup \with-color #(rgb-color 0.4 0.4 0.4) \abs-fontsize #9 #text #}))

% A row of 17 places from right to left, with one letter in each.
#(define-markup-command (letters layout props text) (string?)
   (let* ((row (string-split text #\space))
          (width (ly:output-def-lookup layout 'line-width))
          (step (/ width 17)))
     (apply ly:stencil-add empty-stencil
       (map (lambda (letter place)
              (ly:stencil-translate-axis
               (ly:stencil-aligned-to
                (interpret-markup layout props #{ \markup \rika #24 #letter #}) X CENTER)
               (- width (* step (+ place 0.5))) X))
         row (iota (length row))))))

rule = \markup \with-color #(rgb-color 0.8 0.8 0.8) \draw-hline

\paper {
  #(set-paper-size '(cons (* 180 mm) (* 212 mm)))
  top-margin = 9\mm
  bottom-margin = 5\mm
  left-margin = 12\mm
  right-margin = 12\mm
  indent = 0
  tagline = ##f
  print-page-number = ##f
  markup-markup-spacing = #'((basic-distance . 0) (padding . 2.6))
}

\markup \fill-line {
  \column { \abs-fontsize #24 "Dragomuse Rik’a" \vspace #0.2 \label "Ottoman Turkish rik’a, in regular and bold" }
  \rika-bold #60 "رقعه"
}
\markup \rule

\markup \label "Letters and digits"
\markup \letters "ا ب پ ت ث ج چ ح خ د ذ ر ز ژ س ش ص"
\markup \letters "ض ط ظ ع غ ف ق ك گ ڭ ل م ن و ه ى ء"
\markup \letters "٠ ١ ٢ ٣ ٤ ٥ ٦ ٧ ٨ ٩"
\markup \rule

\markup \fill-line { \label "Regular" \line { \rika #30 "كمانى تتيوس افندينك ساز سماعيسى" \hspace #1 } }
\markup \fill-line { \label "Bold" \line { \rika-bold #30 "كمانى تتيوس افندينك ساز سماعيسى" \hspace #1 } }
\markup \rule

\markup \label \line { "From" \italic "Bir goncaya bir hâra," "a şarkı by Hacı Arif Bey" }
\markup \fill-line { \null \rika #36 "بر غنجه يه بر خاره نگاه ايلدى بلبل" }
\markup \fill-line { \null \label \italic "Bir goncaya bir hâra nigâh eyledi bülbül" }
\markup \fill-line { \null \rika #36 "دردى ايكى اولديغنه آه ايلدى بلبل" }
\markup \fill-line { \null \label \italic "Derdi iki olduğuna âh eyledi bülbül" }

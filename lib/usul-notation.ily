\version "2.26.0"

%% Always close the last volta bracket, whichever barline follows it
\allowVoltaHook "|"
\allowVoltaHook "||"
\allowVoltaHook "!"

%% \VoltaText LABEL TEXT   e.g.  { \VoltaText "II." "Section" c4 d e f }
%% LABEL and TEXT print side by side. Both are required:
%% use "" for one you don't need, e.g.  \VoltaText "Karar" ""
%% Put it first inside an ending to print your own text in the bracket
%% instead of the number. Endings without it keep their number.
VoltaText =
#(define-music-function (label text) (markup? markup?)
   #{ \once \override Score.VoltaBracket.text =
      \markup \normal-text \fontsize #2 \line { #label #text } #})

%% Every dotted (submeasure) barline starts a new measure:
%% it cancels accidentals and, in bars of 16/4 or longer, adds 1 to the
%% printed measure number. In shorter ones, only whole bars are counted.
#(define (Submeasure_as_measure_engraver context)
   (let ((last-key #f)
         (last-number #f)
         (count 0))
     (define (submeasure-index)
       (if (eq? #t (ly:context-property context 'submeasureBarsEnabled #f))
           (let ((pos (ly:moment-main
                       (ly:context-property context 'measurePosition ZERO-MOMENT)))
                 (base (ly:context-property context 'beatBase 1/4)))
             (let loop ((groups (ly:context-property context 'submeasureStructure '()))
                        (end 0)
                        (index 0))
               (if (null? groups)
                   index
                   (let ((end (+ end (* base (car groups)))))
                     (if (< pos end)
                         index
                         (loop (cdr groups) end (1+ index)))))))
           0))
     (make-engraver
      ((process-music engraver)
       (let* ((score (ly:context-find context 'Score))
              (key (cons (ly:context-property score 'internalBarNumber 0)
                         (submeasure-index))))
         (if (not (equal? key last-key))
             (begin
              ;; a dotted barline inside the measure: count it once,
              ;; even when several staves share the same barlines
              (if (and last-key
                       (= (car key) (car last-key))
                       (> (cdr key) (cdr last-key))
                       (>= (ly:context-property context 'measureLength) 16/4)
                       (eqv? last-number
                             (ly:context-property score 'currentBarNumber)))
                  (ly:context-set-property!
                   score 'currentBarNumber (1+ last-number)))
              ;; Its number isn't in parentheses, which are for a line that
              ;; continues a measure. The same when a second ending starts here.
              (if (and last-key
                       (>= (ly:context-property context 'measureLength) 16/4))
                  (ly:context-set-property! score 'measureStartNow #t))
              (set! last-key key)
              (set! count (1+ count))
              (ly:context-set-property! context 'internalBarNumber count)))
         (set! last-number
               (ly:context-property score 'currentBarNumber)))))))

\layout {
  \context {
    \Staff
    \consists #Submeasure_as_measure_engraver
  }
  \context {
    \Score
    barNumberVisibility = #first-bar-number-invisible
  }
}

%% \usul PATTERN TIME-SIGNATURE   e.g.  \usul \DevriKebir 14/2
%% Use in place of \time.
%%  - The pattern is fitted to the time signature, so one pattern
%%    can be used with 14/2, 28/4, 28/8 ...
%%  - Beams follow the pattern, but never join more than a quarter note
%%    (beats that aren't whole quarters, such as 3/8, are left alone).
%%  - Inner parentheses in the pattern place the dotted barlines and turn
%%    them on. To hide them, put \submeasureBarsOff after \usul.
%%  - Time signatures always print as numbers (4/4, not C).
%%  - A pattern can have different versions for different time signatures:
%%    see DevriKebir below.
#(define (usul-versions? x)
   (and (list? x)
        (pair? x)
        (every (lambda (version)
                 (and (pair? version)
                      (or (eq? 'else (car version))
                          (time-signature? (car version)))
                      (optionally-grouped-beat-structure? (cdr version))))
               x)))

#(define (usul-pattern? x)
   (or (optionally-grouped-beat-structure? x)
       (usul-versions? x)))

%% The time signature of the latest \usul, for \usulPattern below
#(define usul-time-sig #f)

usul =
#(define-music-function (pattern-or-versions time-sig)
   ((usul-pattern? '()) time-signature?)
   (set! usul-time-sig time-sig)
   (let* ((pattern
           (if (optionally-grouped-beat-structure? pattern-or-versions)
               pattern-or-versions
               (or (assoc-ref pattern-or-versions time-sig)
                   (assq-ref pattern-or-versions 'else)
                   (begin
                    (ly:input-warning
                     (*location*)
                     "\\usul: no version for this time signature")
                    '()))))
          (grouped? (and (pair? pattern) (pair? (car pattern))))
          (groups (if grouped? pattern (list pattern)))
          (total (apply + (apply append groups)))
          (simple? (and (pair? time-sig)
                        (number? (car time-sig))
                        (number? (cdr time-sig))))
          (fit (and simple? (> total 0) (/ (car time-sig) total))))
     (define (split-beat beat)
       (let ((quarters (* 4 beat)))
         (if (and (integer? quarters) (> quarters 1))
             (make-list quarters 1/4)
             (list beat))))
     (define (common-unit a b)
       (/ (gcd (* (numerator a) (denominator b))
               (* (numerator b) (denominator a)))
          (* (denominator a) (denominator b))))
     (cond
      ((not fit)
       #{ \numericTimeSignature \time $pattern $time-sig #})
      ((not (or (integer? fit) (integer? (/ fit))))
       (ly:input-warning (*location*)
                         "\\usul: pattern adds up to ~a, which does not fit ~a/~a"
                         total (car time-sig) (cdr time-sig))
       #{
         #(if grouped? submeasureBarsOn (make-music 'Music))
         \numericTimeSignature
         \time $pattern $time-sig
       #})
      (else
       (let* ((unit (/ fit (cdr time-sig)))
              (beats (append-map
                      (lambda (group)
                        (append-map (lambda (n) (split-beat (* n unit))) group))
                      groups))
              (sections (map (lambda (group) (* unit (apply + group))) groups))
              (base (fold common-unit (/ (cdr time-sig)) beats))
              (in-base (lambda (x) (/ x base))))
         #{
           #(if grouped? submeasureBarsOn (make-music 'Music))
           \numericTimeSignature
           \time $time-sig
           \set Timing.beatBase = #base
           \set Timing.beatStructure = #(map in-base beats)
           \set Timing.submeasureStructure = #(map in-base sections)
           \set Timing.beamExceptions = #'()
         #})))))

%% Drum patterns (from the DragoMuse library)

%% The two drums, as note names: kdl is the low one, for düm, and kdh the high one, for tek.
drumPitchNames = #'((kdl . loconga) (kdh . hiconga))

%% A stroke on the low drum has its stem up, and every other one down.
#(define (kudum-stem-direction stem)
   (let ((heads (ly:grob-array->list (ly:grob-object stem 'note-heads))))
     (if (every (lambda (head) (positive? (ly:grob-property head 'staff-position))) heads)
         UP
         DOWN)))

%% A staff with a line for each drum: \new DrumStaff { \kudumstaff \drummode { ... } }
kudumstaff = {
  \set DrumStaff.drumStyleTable =
  #(alist->hash-table '((loconga default #f 4) (hiconga default #f -4)))
  \clef percussion
  \override Staff.StaffSymbol.line-positions = #'(4 -4)
  \override Staff.TimeSignature.break-visibility = #end-of-line-invisible
  \override NoteHead.font-size = #-1
  \override Stem.length = #7
  \override Stem.direction = #kudum-stem-direction
  %% Keep the syllables level: one line above the staff, one below
  \override TextScript.outside-staff-priority = ##f
  \override TextScript.staff-padding =
  #(let ((distance (lambda (text . rest)
                     (if (= UP (ly:grob-property text 'direction)) 4 5.5))))
     ;; given twice so that LilyPond also uses it when it plans the pages
     (ly:make-unpure-pure-container distance distance))
  %% Space the notes so neighbouring syllables don't touch
  \override TextScript.extra-spacing-width = #'(-0.3 . 0.3)
  \autoBeamOff
}

%% \usulPattern MUSIC   e.g.  AksakSemaiPattern = \usulPattern \drummode { ... }
%% Makes a pattern that fits itself to the \usul written before it: after
%% \usul \AksakSemai 10/4 its 8ths become quarters, after 10/16 they become 16ths.
%% Write one full cycle, in any note values. With no \usul before it, it prints
%% as written.
%% If a bar of some time signatures has two cycles, list those first, and the pattern is
%% played twice in them:  \usulPattern #'((12 . 8)) \drummode { ... }
usulPattern =
#(define-scheme-function (two-cycles cycle) ((list? '()) ly:music?)
   (define (log2 x)   ; #f unless x is 1, 2, 4 ... or 1/2, 1/4 ...
     (cond ((= x 1) 0)
           ((and (> x 1) (even? (numerator x)))
            (let ((n (log2 (/ x 2)))) (and n (1+ n))))
           ((and (< x 1) (even? (denominator x)))
            (let ((n (log2 (* x 2)))) (and n (1- n))))
           (else #f)))
   (define-music-function () ()
     (let* ((time-sig usul-time-sig)
            (simple? (and (pair? time-sig)
                          (number? (car time-sig))
                          (number? (cdr time-sig))))
            (music (if (member time-sig two-cycles)
                       #{ #(ly:music-deep-copy cycle) #(ly:music-deep-copy cycle) #}
                       cycle))
            (written (ly:moment-main (ly:music-length music)))
            (doublings (if simple?
                           (log2 (/ (car time-sig) (cdr time-sig) written))
                           0)))
       (if (not doublings)
           (ly:input-warning (*location*)
                             "\\usulPattern: a pattern ~a long does not fit ~a/~a"
                             written (car time-sig) (cdr time-sig)))
       #{ \shiftDurations #(- (or doublings 0)) 0 #(ly:music-deep-copy music) #})))

%% A syllable under or over a stroke. In the shorter usuls, the vowels show how many beats
%% the stroke lasts: düm, düüm, düüüm.
syllable =
#(define-scheme-function (text) (string?)
   #{ \markup \fontsize #-2 \halign #-0.5 $text #})

DUM = \syllable "düm"
DUUM = \syllable "düüm"
DUUUM = \syllable "düüüm"
DUUUUM = \syllable "düüüüm"
DU = \syllable "dü"
DUU = \syllable "düü"
ME = \syllable "me"
MEE = \syllable "mee"
TEK = \syllable "tek"
TEEK = \syllable "teek"
TEEEK = \syllable "teeek"
TE = \syllable "te"
TEE = \syllable "tee"
TEEE = \syllable "teee"
KE = \syllable "ke"
KEE = \syllable "kee"
KEEE = \syllable "keee"
KA = \syllable "kâ"
KAA = \syllable "kââ"
TA = \syllable "ta"
TAA = \syllable "taa"
HEK = \syllable "hek"
HEEK = \syllable "heek"

%% Usul Definitions

%% NimSofyan - 2 beat cycle
NimSofyan = 1,1

NimSofyanPattern = \usulPattern \drummode {
  kdl4^\DUM kdh_\TEK
}

%% Semai - 3 beat cycle
Semai = 1,1,1

SemaiPattern = \usulPattern \drummode {
  kdl4^\DUM kdh_\TEK kdh_\TEK
}

%% Sofyan - 4 beat cycle
Sofyan = 1,1,1,1

SofyanPattern = \usulPattern \drummode {
  kdl2^\DUUM kdh4_\TE kdh_\KE
}

SofyanVelvele = \usulPattern \drummode {
  kdl4^\DUUM kdh8_\TE kdh_\KE kdh4_\TEEK kdh_\KAA
}

%% TurkAksagi - 5 beat cycle
TurkAksagi = 2,2,1

TurkAksagiPattern = \usulPattern \drummode {
  kdl4^\DUUM
  kdh4_\TEEK kdh8_\TEK
}

TurkAksagiVelvele = \usulPattern \drummode {
  kdl8^\DUM kdh16_\TE kdh_\KE
  kdh8_\TEK kdh_\KA kdh16_\TE kdh_\KE
}

%% YurukSemai - 6 beat cycle. 12/8 is two cycles in one bar, with beams of 3+3+3+3;
%% otherwise (6/8, 6/4 ...): 2+1+2+1
YurukSemai =
#'(((12 . 8) . (3 3 3 3))
   (else     . (2 1 2 1)))

YurukSemaiPattern = \usulPattern #'((12 . 8)) \drummode {
  kdl8^\DUM kdh_\TEK kdh_\TEK
  kdl8^\DUM kdh4_\TEEK
}

YurukSemaiVelvele = \usulPattern #'((12 . 8)) \drummode {
  kdl8^\DUM kdh_\TEK kdh_\KA
  kdl16^\DU kdh_\ME kdh8_\TEK kdh_\KA
}

%% SenginSemai - 6 beat cycle
SenginSemai = 2,1,1,2

SenginSemaiPattern = \usulPattern \drummode {
  kdl4^\DUM kdh_\TEK kdh_\TEK
  kdl4^\DUM kdh2_\TEEK
}

%% DevriHindi - 7 beat cycle
DevriHindi = 2,1,2,2

DevriHindiPattern = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK kdh_\TEK
  kdl4^\DUUM
  kdh4_\TEEK
}

DevriHindiVelvele = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK kdh_\TEK
  kdl8^\DU kdh_\ME
  kdh8_\TEK kdh_\TEK
}

DevriHindiVelveleTwo = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK kdh_\TEK
  kdl16^\DU kdh_\ME kdl8^\DUM
  kdh8_\TEK kdh16_\TE kdh_\KE
}

%% DevriTuran - 7 beat cycle. If 7/16: 4+3; otherwise (7/8 ...): 2+2+2+1
DevriTuran =
#'(((7 . 16) . (4 3))
   (else     . (2 2 2 1)))

DevriTuranPattern = \usulPattern \drummode {
  kdl4^\DUUM
  kdh4_\TEEK
  kdh4._\TEEEK
}

DevriTuranVelvele = \usulPattern \drummode {
  kdl8^\DU kdh_\ME
  kdh8_\TE kdh_\KE
  kdh8_\TE kdh_\KE kdh16_\TE kdh_\KE
}

%% Duyek - 8 beat cycle
Duyek = 1,2,1,2,2

DuyekPattern = \usulPattern \drummode {
  kdl8^\DUM kdh4_\TEEK kdh8_\TEK
  kdl4^\DUUM kdh_\TEEK
}

DuyekVelvele = \usulPattern \drummode {
  kdl8^\DUM kdh16_\TE kdh_\KE kdh8_\TEK kdh_\KA
  kdl16^\DU kdh_\ME kdl8^\DUM kdh_\HEK kdh16_\TE kdh_\KE
}

%% AgirDuyek - 8 beat cycle
AgirDuyek = 1,1,1,1,1,1,1,1

AgirDuyekPattern = \usulPattern \drummode {
  kdl4^\DUM kdh2_\TEEK kdh4_\TEK
  kdl2^\DUUM kdh_\TEEK
}

AgirDuyekVelvele = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE
}

%% Musemmen - 8 beat cycle
Musemmen = 2,1,2,3

MusemmenPattern = \usulPattern \drummode {
  kdl4.^\DUUUM
  kdh4_\TEEK
  kdh4._\TEEEK
}

MusemmenVelvele = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK kdh_\KA
  kdh8_\TEK kdh_\KA
  kdh8_\TEK kdh_\KA kdh16_\TE kdh_\KE
}

%% Aksak - 9 beat cycle. If 9/16: 2+2+2+3; otherwise (9/8 ...): 2+2+2+2+1
Aksak =
#'(((9 . 16) . (2 2 2 3))
   (else     . (2 2 2 2 1)))

AksakPattern = \usulPattern \drummode {
  kdl4^\DUUM
  kdl8^\TE kdh_\KE
  kdl4^\DUUM
  kdh4_\TEEK kdh8_\TEK
}

AksakVelvele = \usulPattern \drummode {
  kdl8^\DUM kdh16_\TE kdh_\KE
  kdh8_\TEK kdh_\KA
  kdl16^\DU kdh_\ME kdl8^\DUM
  kdh4_\TEK kdh16_\TE kdh_\KE
}

%% AgirAksak - 9 beat cycle. Dotted barline after 4: 4+5
AgirAksak = #'((1 1 1 1) (1 1 1 1 1))

AgirAksakPattern = \usulPattern \drummode {
  \AksakPattern
}

AgirAksakPatternTwo = \usulPattern \drummode {
  kdl2^\DUUM kdh_\TEEK
  kdl2^\DUUM
  kdh2_\TEEK kdh4_\TEK
}

AgirAksakVelvele = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE
  kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM
  kdh2_\TEK kdh8_\TE kdh_\KE
}

%% CifteSofyan - 9 beat cycle
CifteSofyanPattern = \usulPattern \drummode {
  kdl4^\DUUM
  kdh4_\TEEK
  kdl4^\DUUM
  kdh4._\TEEEK
}

CifteSofyanVelvele = \usulPattern \drummode {
  kdl8^\DU kdh_\ME
  kdh8_\TE kdh_\KE
  kdl8^\DU kdh_\ME
  kdh8_\TE kdh_\KE kdh16_\TE kdh_\KE
}

%% Evfer - 9 beat cycle
Evfer = 2,2,2,1,2

EvferPattern = \usulPattern \drummode {
  kdl4^\DUUM
  kdl8^\TE kdh_\KE
  kdl4^\DUUM
  kdh8_\TEK kdh4_\TEEK
}

EvferVelvele = \usulPattern \drummode {
  kdl8^\DUM kdh16_\TE kdh_\KE
  kdh8_\TEK kdh_\KA
  kdl16^\DU kdh_\ME kdl8^\DUM
  kdh8_\TEK kdh4_\TEEK
}

%% RaksAksagi - 9 beat cycle
RaksAksagi = 2,3,2,2

RaksAksagiPattern = \usulPattern \drummode {
  kdl4^\DUUM
  kdh4._\TEEEK
  kdl4^\DUUM
  kdh4_\TEEK
}

RaksAksagiVelvele = \usulPattern \drummode {
  kdl8^\DU kdh_\ME
  kdh8_\TE kdh_\KE kdh16_\TE kdh_\KE
  kdl8^\DU kdh_\ME
  kdh8_\TE kdh_\KE
}

%% Karsilama - 9 beat cycle
Karsilama = 2,2,2,1,2

%% Tamzara - 9 beat cycle
Tamzara = 2,2,2,1,2

%% Oynak - 9 beat cycle
Oynak = 2,1,2,2,2

%% Zeybek - 9 beat cycle
Zeybek = 2,2,2,2,1

%% AgirZeybek - 9 beat cycle
AgirZeybek = 1,1,1,1,1,1,1,1,1

%% AksakSemai - 10 beat cycle
AksakSemai = 2,1,2,2,2,1

AksakSemaiPattern = \usulPattern \drummode {
  kdl4^\DUUM kdl8^\TE
  kdh4_\KAA
  kdl4^\DUUM
  kdh4_\TEEK kdh8_\TEK
}

AksakSemaiVelvele = \usulPattern \drummode {
  kdl8^\DUM kdh16_\TE kdh_\KE kdh8_\TEK
  kdh8_\KA kdh16_\TE kdh_\KE
  kdl16^\DU kdh_\ME kdl8^\DUM
  <kdl kdh>4_\HEEK kdh16_\TE kdh_\KE
}

%% AgirAksakSemai - 10 beat cycle
AgirAksakSemai = 1,1,1,1,1,1,1,1,1,1

AgirAksakSemaiPattern = \usulPattern \drummode {
  kdl2^\DUUM kdl4^\TE
  kdh2_\KAA
  kdl2^\DUUM
  kdh2_\TEEK kdh4_\TEK
}

%% Curcuna - 10 beat cycle. If 10/16: 3+2+2+3; otherwise (10/8 ...): 2+1+2+2+2+1
Curcuna =
#'(((10 . 16) . (3 2 2 3))
   (else      . (2 1 2 2 2 1)))

CurcunaPattern = \usulPattern \drummode {
  kdl4^\DUUM kdl8^\TE
  kdh4_\KAA
  kdl4^\DUUM
  kdh4_\TEEK kdh8_\TEK
}

%% CengiHarbi - 10 beat cycle
CengiHarbi = 1,1,1,1,1,1,1,1,1,1

CengiHarbiPattern = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK
  kdl8^\DUM kdh_\TEK
  kdl8^\DUM kdh_\TEK kdh_\TEK
  kdl8^\DUM kdh_\TEK kdh_\TEK
}

%% NimFahte - 10 beat cycle
NimFahte = 2,2,2,2,2

%% LenkFahte - 10 beat cycle. Dotted barline after 6: 6+4
LenkFahte = #'((2 2 2) (2 2))

LenkFahtePattern = \usulPattern \drummode {
  kdl2^\DUUM kdh2._\TEEEK kdl4^\DUM
  kdh2_\TEEK kdl4^\TE kdh_\KE
}

%% TekVurus - 11 beat cycle
TekVurus = 2,2,1,2,2,2

TekVurusPattern = \usulPattern \drummode {
  kdl4^\DUUM kdh_\TEEK kdh8_\TEK
  kdl4^\DUUM kdh_\TEEK kdh_\TEEK
}

%% Firenkcin - 12 beat cycle
Firenkcin = 1,2,1,2,1,1,1,1,1,1

FirenkcinPattern = \usulPattern \drummode {
  kdl8^\DUM kdl4^\DUUM
  kdl8^\DUM kdl4^\DUUM
  kdl8^\TE kdh_\KE
  kdl8^\TE kdh_\KE
  kdl8^\TE kdh_\KE
}

%% IkizAksak - 12 beat cycle
IkizAksak = 1,1,1,2,2,2,2,1

IkizAksakPattern = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK kdh_\TEK kdl4^\DUUM kdh_\TEEK
  kdl4^\DUUM kdh_\TEEK kdh8_\TEK
}

%% NimCenber - 12 beat cycle
NimCenber = 2,1,1,2,2,2,1,1

NimCenberPattern = \usulPattern \drummode {
  kdl4^\DUUM kdl8^\TE kdh_\KE
  kdl4^\DUUM kdl^\TAA <kdl kdh>_\HEEK
  kdl8^\TE kdh_\KE
}

%% BilesikSofyan - 12 beat cycle
BilesikSofyan = 3,3,3,3

BilesikSofyanPattern = \usulPattern \drummode {
  kdl4.^\DUUUM kdh4.^\DUUUM
  kdl4.^\TEEE kdh4._\KEEE
}

%% CenberAgir - 12 beat cycle
CenberAgir = 1,1,1,1,1,1,1,1,1,1,1,1

CenberAgirPattern = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdl8^\DU kdh_\ME kdl4^\DUM kdl4^\DUM
  kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh4_\TEK kdh_\KA
}

%% NimEvsat - 13 beat cycle
NimEvsat = 1,1,1,2,4,4

NimEvsatPattern = \usulPattern \drummode {
  kdl8^\TE kdh_\KE kdl^\TE kdh4_\KAA
  kdl2^\DUUUUM
  kdl2^\DUUUUM
}

%% SarkiDevriRevani - 13 beat cycle
SarkiDevriRevani = 1,1,1,2,2,2,2,1,1

SarkiDevriRevaniPattern = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK kdh_\TEK
  kdl4^\DUUM kdh_\TEEK
  kdl4^\DUUM kdh_\TEEK
  kdl8^\TE kdh_\KE
}

%% BektasiDevriRevani - 13 beat cycle
BektasiDevriRevani = 2,1,1,2,2,1,2,1,1

BektasiDevriRevaniPattern = \usulPattern \drummode {
  kdl4^\DUUM kdh8_\TE kdh_\KE
  kdl4^\DUUM kdh_\TEEK kdh8_\TEK
  kdl4^\DUUM kdh8_\TE kdh_\KE
}

%% AyinDevriRevani - 14 beat cycle. If 14/16: 3+4+3+4; otherwise (14/8 ...): 2+1+2+2+2+1+2+2
AyinDevriRevani =
#'(((14 . 16) . (3 4 3 4))
   (else      . (2 1 2 2 2 1 2 2)))

AyinDevriRevaniPattern = \usulPattern \drummode {
  kdl4.^\DUUUM
  kdl4^\DUUM kdh_\TEEK
  kdl4.^\DUUUM
  kdh4_\TEEK kdh_\TEEK
}

AyinDevriRevaniVelvele = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdh_\TEK kdh_\KA
  kdl16^\DU kdh_\ME kdl8^\DU kdh_\ME
  kdh8_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

%% DevriRevan - 14 beat cycle
DevriRevan = 2,1,2,2,1,2,2,2

%% DevriKebir - 14 beat cycle. If 14/8 or 14/16: one dotted barline after 7; otherwise (14/4, 14/2 ...): 3+2+2+3+2+2
DevriKebir =
#'(((14 . 8)  . ((2 1 2 2) (2 1 2 2)))
   ((14 . 16) . ((2 1 2 2) (2 1 2 2)))
   (else      . ((1 1 1) (1 1) (1 1) (1 1 1) (1 1) (1 1))))

DevriKebirPattern = \usulPattern \drummode {
  kdl2^\DUM kdl^\DUM kdh_\TEK
  kdl1^\DUM
  kdh1_\TEK
  kdh1_\TEK kdl2^\DUM
  kdh1_\TEK
  kdl4^\TE kdh_\KA kdl^\TE kdh_\KA
}

DevriKebirPatternTwo = \usulPattern \drummode {
  kdl2^\DUM kdl^\DUM kdh_\TEK
  kdl4^\DUM kdh_\TEK kdl8^\TE kdh_\KE kdl4^\DUM
  kdh2_\TEK kdh_\TEK
  kdh2_\TEK kdl^\DUM kdl^\DUM
  kdh2_\TA <kdl kdh>_\HEK
  kdl4^\TE kdh_\KA kdl^\TE kdh_\KA
}

DevriKebirVelvele = \usulPattern \drummode {
  kdl4^\DUM kdl^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdl4^\DUM kdh_\TEK
  kdh8_\TE kdh_\KE kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE
  kdh4_\TEK kdh_\KA kdl8^\DU kdh_\ME kdl4^\DUM
  kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdl8^\DU kdh_\ME kdl4^\DUM
  kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

DevriKebirVelveleTwo = \usulPattern \drummode {
  kdl4^\DUM kdh_\TEK kdl8^\DU kdh_\ME kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE
  kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdl4^\DUM
  <kdl kdh>2_\HEK <kdl kdh>_\HEK
  <kdl kdh>4_\HEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdl8^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh8_\TE kdh_\KE kdh_\TE kdh_\KE kdl^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

DevriKebirVelveleThree = \usulPattern \drummode {
  kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE
  kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdl4^\DUM
  <kdl kdh>2_\TEK <kdl kdh>_\TEK
  <kdl kdh>4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdl8^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh8_\TE kdh_\KE kdh_\TE kdh_\KE kdl^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

DevriKebirVelveleFaisal = \usulPattern \drummode {
  kdl4 kdh kdl kdl8 kdl kdh4 r
  kdl4 kdh kdh kdl8 kdl
  <kdl kdh>4 r <kdl kdh> r
  <kdl kdh>4 r kdh kdh kdl r
  kdh4 kdh kdl r
  kdh4 r kdh kdh
}

%% Kantemir's pattern, in shorter note values. Printed as written, without \usulPattern
DevriKebirKantemir = \drummode {
  kdl8 kdl kdh
  kdl4
  kdh4
  kdh8 kdl kdl
  kdh4
  kdh16 kdh kdh kdh
}

%% MuzaafDevriKebir - two DevriKebir cycles. Printed as written, without \usulPattern,
%% which would squeeze both cycles into one
MuzaafDevriKebirVelvele = {
  \DevriKebirVelvele
  \drummode {
    <kdl kdh>4_\HEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh8_\TE kdh_\KE kdh4_\TEK
    kdh4_\KA kdh8_\TE kdh_\KE kdl4^\DU kdh_\ME
    kdl8^\DU kdh_\ME kdl^\DU kdh_\ME kdh4_\TEK kdh_\KA
    kdh4_\TEK kdh_\KA kdl^\DU kdh_\ME kdl8^\DU kdh_\ME kdl^\DU kdh_\ME
    kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
    kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  }
}

MuzaafDevriKebirVelveleTwo = \drummode {
  kdl4^\DUM kdl^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdl4^\DUM kdh_\TEK
  kdh8_\TE kdh_\KE kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE
  kdh4_\TEK kdh_\KA kdh8_\TE kdh_\KE kdl4^\DUM
  kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh8_\TE kdh_\KE kdl4^\DUM
  kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  <kdl kdh>4_\HEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh8_\TE kdh_\KE kdh4_\TEK
  kdh4_\KA kdh8_\TE kdh_\KE kdl4^\DU kdh_\ME
  kdl8^\DU kdh_\ME kdl^\DU kdh_\ME kdh4_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdl^\DU kdh_\ME kdl8^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

%% Raksan - 15 beat cycle
Raksan = 1,1,1,2,1,2,2,2,1,2

RaksanPattern = \usulPattern \drummode {
  kdl8^\DUM kdh_\TEK kdh_\TEK
  kdl4^\DUUM kdh8_\TE kdh4_\KAA
  kdl4^\DUUM kdh_\TEEK
  kdl8^\TE kdh4_\KAA
}

%% NimBerefsan - 16 beat cycle
NimBerefsan = 2,1,2,1,2,2,2,2,2

NimBerefsanPattern = \usulPattern \drummode {
  kdl4^\DUM kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM kdh4_\TEK kdh8_\TE kdh_\KE
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM kdh4_\TEK kdh8_\TE kdh_\KE
  kdh4_\TEK kdh_\KA kdh4_\TEK kdh_\KA
}

%% CifteDuyek - 16 beat cycle. Dotted barlines: 4+4+4+4
CifteDuyek = #'((1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1))

CifteDuyekPattern = \usulPattern \drummode {
  kdl2^\DUM kdh1_\TEK kdh2_\TEK
  kdl2^\DUM kdl^\DUM
  kdh2_\TEK kdl4^\TE kdh_\KE
}

CifteDuyekVelvele = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh8_\TE kdh_\KE
  kdl4^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
}

CifteDuyekVelveleTimucin = \usulPattern \drummode {
  kdl4 kdl kdh8 kdh kdh kdh kdh4 kdh kdh kdh
  kdl8 kdh kdl kdh kdh kdh kdh kdh kdh4 kdh kdh kdh
}

%% Fer - 16 beat cycle. Dotted barlines: 4+4+4+4
Fer = #'((1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1))

FerPattern = \usulPattern \drummode {
  kdl2 kdl4 kdh
  kdl2 kdh
  kdl4 kdh kdl8 kdh kdl4
  kdh2 kdl8 kdh kdl kdh
}

%% Fahte - 20 beat cycle. Dotted barlines: 4+6+6+4
Fahte = #'((1 1 1 1) (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1))

FahtePattern = \usulPattern \drummode {
  kdl2^\DUM kdl4^\DUM kdl^\DUM
  kdh2_\TEK kdh_\TEK kdh_\TEK
  kdl2^\DUM kdh_\TA <kdl kdh>_\HEK
  kdl4^\TE kdh_\KE kdl^\TE kdh_\KE
}

FahteVelvele = \usulPattern \drummode {
  kdl4^\DUM kdl8^\DU kdh_\ME kdl4^\DUM kdl^\DUM
  kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdh4_\TE kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

FahteVelveleTwo = \usulPattern \drummode {
  kdl4^\DUM kdl^\DUM kdl8^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh8_\TE kdh_\KE kdh_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl^\DU kdh_\ME kdh_\TE kdh_\KE kdh_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

%% Cenber - 24 beat cycle. Dotted barlines: 4+4+6+6+4
Cenber = #'((1 1 1 1) (1 1 1 1) (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1))

CenberPattern = \usulPattern \drummode {
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl2^\DUM kdl4^\DUM kdl^\DUM
  kdh2_\TEK kdh_\TEK kdh_\TEK
  kdl2^\DUM kdh_\TEK <kdl kdh>_\HEK
  kdl4^\TE kdh_\KE kdl^\TE kdh_\KE
}

CenberVelvele = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdl8^\DU kdh_\ME kdl4^\DUM kdl^\DUM
  kdh4_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

CenberVelveleTwo = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdl^\DUM kdh8_\TE kdh_\KE kdh_\TE kdh_\KE
  kdh4_\TEK kdh_\KA kdl^\DU kdh_\ME kdl8^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh8_\TE kdh_\KE kdh_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

CenberVelveleThree = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdl^\DUM kdl8^\TE kdh_\KE kdl^\TE kdh_\KE
  kdh8_\TE kdh_\KE kdh_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl^\DU kdh_\ME kdh_\TE kdh_\KE kdh_\TE kdh_\KE kdl^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

AgirCenberVelvele = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdl^\DUM kdl^\DUM <kdl kdh>_\HEK kdh8_\TE kdh_\KE
  kdl4^\DUU kdh_\MEE kdl8^\DU kdh_\ME kdl^\DU kdh_\ME kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  <kdl kdh>2_\HEEK <kdl kdh>_\HEEK <kdl kdh>4_\HEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA kdh8_\TE kdh_\KE
  kdl4^\DUU kdh_\MEE kdl8^\DU kdh_\ME kdl^\DU kdh_\ME kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  <kdl kdh>2_\HEEK <kdl kdh>_\HEEK <kdl kdh>4_\HEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
}

%% NimSakil - 24 beat cycle. Dotted barlines: 4+6+6+4+4
NimSakil = #'((1 1 1 1) (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1))

NimSakilPattern = \usulPattern \drummode {
  kdl2 kdl4 kdh
  kdl2 kdl4 kdh kdl kdh
  kdl2 kdl4 kdh kdl8 kdh kdl4
  kdh1
  kdl4 kdh kdl kdh
}

%% BesteDevriRevan - 26 beat cycle. Dotted barlines: 5+4+4+5+4+4
BesteDevriRevan = #'((1 1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1 1) (1 1 1 1) (1 1 1 1))

BesteDevriRevanPattern = \usulPattern \drummode {
  kdl1 ~ kdl4
  kdl1
  kdh1
  kdl1 ~ kdl4
  kdl1
  kdh1
}

%% Evsat - 26 beat cycle. Dotted barlines: 5+4+4+5+4+4
Evsat = #'((2 2 1) (2 2) (2 2) (2 2 1) (2 2) (2 2))

EvsatPattern = \usulPattern \drummode {
  kdl8 kdh kdl kdh4
  kdl4 kdh
  kdl4 kdl
  kdh4 kdl8 kdh4
  kdl2
  kdl2
}

%% Remel - 28 beat cycle. Dotted barlines: 4+6+4+6+4+4
Remel = #'((1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1))

RemelPattern = \usulPattern \drummode {
  kdl2 kdl4 kdh
  kdl2 kdl4 kdh kdl kdh
  kdl2 kdl4 kdh
  kdl2 kdl kdh
  kdl4 kdh kdl kdl
  kdh2 kdl4 kdh
}

%% Muhammes - 32 beat cycle. Dotted barlines every 4 beats: 8 sections (32/4 ...), or 4 sections if 16/4 or 16/2
Muhammes =
#'(((16 . 4) . ((1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1)))
   ((16 . 2) . ((1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1)))
   (else     . ((1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1))))

MuhammesPattern = \usulPattern \drummode {
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl2^\DUM kdh_\TEK
  kdl2^\DUM kdl^\DUM
  kdh2_\TEK kdl4^\TE kdh_\KE
  kdl2^\DUM kdh_\TEK
  kdl4^\TE kdh_\KE kdl2^\DUM
  kdh2_\TA <kdl kdh>_\HEK
  kdl4^\TE kdh_\KE kdl^\TE kdh_\KE
}

MuhammesVelvele = \usulPattern \drummode {
  kdl4^\DUM kdl^\DUM kdh_\TEK kdh8_\TE kdh_\KE
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  kdl4^\DU kdh_\ME kdl8^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  <kdl kdh>2_\HEK <kdl kdh>_\HEK
  <kdl kdh>4_\HEK kdh8_\TEK kdh_\KE kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl^\DU kdh_\ME kdh_\TE kdh_\KE kdh_\TE kdh_\KE
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

MuhammesVelveleTwo = \usulPattern \drummode {
  kdl4 kdh8 kdh kdh4 kdh
  kdl4 kdl8 kdl kdh4 kdh8 kdh
  kdl4 kdh8 kdh kdl4 kdl8 kdl
  kdh4 kdh8 kdh kdh4 kdh
  kdl4 kdh8 kdh kdh4 kdh
  kdh4 kdh kdl kdl8 kdl
  kdh4 kdh8 kdh kdh4 kdh
  kdh4 kdh kdh kdh
}

%% Hafif - 32 beat cycle. If 32/8: one dotted barline after 16; otherwise (32/4, 16/2 ...): 8 equal sections
Hafif =
#'(((32 . 8) . ((2 2 2 2 2 2 2 2) (2 2 2 2 2 2 2 2)))
   (else     . ((1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1))))

HafifPattern = \usulPattern \drummode {
  kdl4^\DUM kdh_\TEK kdh2_\TEK
  kdl4^\DUM kdh_\TEK kdh2_\TEK
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl4^\DUM kdh_\TEK kdh2_\TEK
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl4^\DUM kdh_\TEK kdl^\DUM kdh_\TEK
  kdl4^\DUM kdh_\TEK kdl^\DUM kdl^\DUM
  kdh2_\TEK kdl4^\TE kdh_\KE
}

HafifPatternTwo = \usulPattern \drummode {
  kdl4^\DUM kdh_\TEK kdh2_\TEK
  kdl4^\DUM kdh_\TEK kdh2_\TEK
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl4^\DUM kdh_\TEK kdh2_\TEK
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl4^\DUM kdl^\DUM kdh_\TEK kdl8^\TE kdh_\KE
  kdl4^\DUM kdh_\TEK kdl8^\TE kdh_\KE kdl4^\DUM
  kdh4_\TA <kdl kdh>_\HEK kdl8^\TE kdh_\KE kdl^\TE kdh_\KE
}

HafifVelvele = \usulPattern \drummode {
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl^\DU kdh_\ME kdh4_\TEK kdh_\KA
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DU kdh_\ME kdl8^\DU kdh_\ME kdl^\DU kdh_\ME
  kdh8_\TE kdh_\KE kdh_\TE kdh_\KE <kdl kdh>4_\HEK kdh8_\TE kdh_\KE
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

HafifVelveleTwo = \usulPattern \drummode {
  kdl4 kdh8 kdh kdh4 kdh
  kdl8 kdh kdh kdh kdh4 kdh
  kdl4 kdl kdh kdh8 kdh
  kdl8 kdh kdh kdh kdh4 kdh
  kdl4 kdl kdh kdh8 kdh
  kdl8 kdh kdl kdh kdh kdh kdh kdh
  kdl8 kdh kdh kdh kdh4 kdh
  kdh4 kdh kdh kdh
}

%% Kantemir's pattern, in shorter note values. Printed as written, without \usulPattern
HafifKantemir = \drummode {
  kdl8^\DUM kdh_\TEK kdh4_\TEEK
  kdl8^\DUM kdh_\TEK kdh4_\TEEK
  kdl4^\DUUM kdh8_\TE kdh_\KE
  kdl8^\DUM kdh_\TEK kdh4_\TEEK
  kdl4^\DUUM kdh8_\TE kdh_\KE
  kdl8^\DUM kdl^\DUM kdh_\TEK kdh16_\TE kdh_\KE
  kdl8^\DUM kdh_\TEK kdh16_\TE kdh_\KE kdl8^\DUM
  kdh4_\TEEK kdh16_\TE kdh_\KE kdh_\TE kdh_\KE
}

%% Berefsan - 32 beat cycle. Dotted barlines: 6+6+4+4+4+4+4
Berefsan = #'((2 2 2) (2 2 2) (2 2) (2 2) (2 2) (2 2) (2 2))

BerefsanPattern = \usulPattern \drummode {
  kdl1^\DUM kdh2_\TEK
  kdl1^\DUM kdh2_\TEK
  kdl1^\DUM
  kdl2^\DUM kdh_\TEK
  kdl2^\DUM kdl^\TEK
  kdh2_\TA <kdl kdh>_\HEK
  kdl4^\TEK kdh_\KA kdl^\TEK kdh_\KA
}

BerefsanVelvele = \usulPattern \drummode {
  kdl4^\DUM kdl^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdl^\DUM kdh_\TEK kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE
  kdl4^\DUM kdh8_\TE kdh_\KE kdh4_\TEK kdh_\KA
  kdl8^\DU kdh_\ME kdl4^\DUM kdh_\TEK kdh8_\TE kdh_\KE
  kdh4_\TEK kdh_\KA kdh_\TEK kdh_\KA
}

BerefsanVelveleTimucin = \usulPattern \drummode {
  kdl2 kdl kdh
  kdh8 kdh kdh kdh kdh4 kdh kdh kdh
  kdl4 kdh kdl8 kdh kdl kdh
  kdh8 kdh kdh kdh
  kdh4 kdh kdh kdh
  <kdl kdh>2 <kdl kdh>4 kdh8 kdh
  kdh4 kdh kdh kdh kdh kdh
}

%% Sakil - 48 beat cycle. Dotted barlines: 4+6+4+6+6+6+4+4+4+4
Sakil = #'((1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1))

SakilPattern = \usulPattern \drummode {
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl2^\DUM kdl4^\TE kdh_\KE kdl^\TE kdh_\KE
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl8^\DUM kdh_\TEK kdl16^\TE kdh_\KE kdl8^\DUM kdh2_\TEK kdh_\TEK
  kdl2^\DUM kdl^\DUM kdh_\TEK
  kdl2^\DUM kdh_\TEK kdh_\TEK
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl4^\DUM kdl^\DUM kdh_\TEK kdl8^\TE kdh_\KE
  kdl4^\DUM kdh_\TEK kdl8^\TE kdh_\KE kdl4^\DUM
  kdh4_\TA kdh_\HEK kdl8^\TE kdh_\KE kdl^\TE kdh_\KE
}

AgirSakilPattern = \usulPattern \drummode {
  \SakilPattern
}

%% Kantemir's pattern, in shorter note values. Printed as written, without \usulPattern
SakilKantemir = \drummode {
  kdl4 kdh8 kdh
  kdl4 kdh8 kdh kdh kdh
  kdl4 kdh8 kdh
  kdl4 kdh kdh
  kdl4 kdl kdh
  kdl4 kdh kdh
  kdl4 kdh8 kdh
  kdl8 kdl kdh kdh16 kdh
  kdl8 kdh kdh16 kdh kdl8
  kdh4 kdh16 kdh kdh kdh
}

%% Havi - 64 beat cycle. Dotted barlines: 4+4+6+6, then 4 eleven times
Havi =
#'((1 1 1 1) (1 1 1 1) (1 1 1 1 1 1) (1 1 1 1 1 1)
   (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1)
   (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1))

HaviPattern = \usulPattern \drummode {
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl2^\DUM kdl4^\TE kdh_\KE kdl^\TE kdh_\KE
  kdl2^\DUM kdl4^\TE kdh_\KE kdl^\TE kdh_\KE
  kdl2^\DUM kdh_\TEK
  kdl2^\DUM kdl^\DUM
  kdl4^\TE kdh_\KE kdl^\TE kdh_\KE
  kdl2^\DUM kdl4^\TE kdh_\KE
  kdl4^\DUM kdl^\DUM kdh2_\TEK
  kdl4^\TE kdh_\KE kdl2^\DUM
  kdh2_\TEK kdl4^\TE kdh_\KE
  kdl4^\DUM kdh_\TEK kdh2_\TEK
  kdl4^\DUM kdh_\TEK kdh2_\TEK
  kdl4^\DUM kdh_\TEK kdl^\DUM kdl^\DUM
  kdh2_\TEK kdl4^\TE kdh_\KE
}

%% DarbiFetih - 88 beat cycle. Dotted barlines: 4+6+4+4+4+4+6+6+4+4+6, then 4 nine times
DarbiFetih =
#'((1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1)
   (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1 1 1)
   (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1)
   (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1))

%% Zencir - 120 beat cycle: CifteDuyek, Fahte, Cenber, DevriKebir and Berefsan in turn, a line for
%% each. Dotted barlines where theirs are, and between them
Zencir =
#'((1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1)
   (1 1 1 1) (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1)
   (1 1 1 1) (1 1 1 1) (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1)
   (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1)
   (1 1 1 1 1 1) (1 1 1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1) (1 1 1 1))

ZencirVelvele = \usulPattern {
  \CifteDuyekVelvele
  \FahteVelvele
  \CenberVelvele
  \DevriKebirVelvele
  \BerefsanVelvele
}

ZencirVelveleTwo = \usulPattern {
  \CifteDuyekVelveleTimucin
  \FahteVelveleTwo
  \CenberVelveleTwo
  \DevriKebirVelveleThree
  \BerefsanVelveleTimucin
}

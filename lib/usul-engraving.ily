%% What the usuls in usul-notation.ily are built from: beams, barlines and the kudüm staff.
%%
%% By Adam Good, 2012.

\version "2.26.0"

%%%%%%%%%% Beams

% An usul's beams follow Timing.beatStructure, in beats of its time signature. This makes
% an exception for one note value and everything shorter: \beamGroups 1/16 4,4,4,4,2 beams
% sixteenths in four groups of four and one of two.
beamGroups =
#(define-music-function (note groups) (fraction? number-list?)
   #{ \set Timing.beamExceptions = #`((end . ((,note . ,groups)))) #})

% Beams that never go past a quarter note, whatever the time signature counts in. There are
% enough beats for the longest usul, Zencîr. Goes after \time.
quarterBeams = {
  \set Timing.beatBase = #1/4
  \set Timing.beatStructure = #(make-list 120 1)
  \set Timing.beamExceptions = #'()
}

%%%%%%%%%% Barlines

% In a long usul, every section gets a bar number, so that they are easy to count. This is how
% long the usul has to be, 20/4. In a shorter one, only whole bars get a number.
#(define long-usul 20/4)

% Whether a barline of this type starts a new bar number: an invisible one ("") never does, and
% a dotted one ("!") only in a long usul.
#(define (new-number? context type)
   (cond ((string-null? type) #f)
         ((string=? type "!")
          (>= (ly:context-property context 'measureLength) long-usul))
         (else #t)))

% Starts a new bar number where a bar doesn't end by itself. With measureStartNow, a number at
% the start of a line isn't in brackets, as if inside a bar. It also shows that another staff
% has counted this barline already.
#(define (add-bar-number context)
   (let ((timing (ly:context-property-where-defined context 'currentBarNumber)))
     (if (not (eq? #t (ly:context-property context 'measureStartNow)))
         (begin
          (ly:context-set-property! timing 'currentBarNumber
                                    (1+ (ly:context-property context 'currentBarNumber)))
          (ly:context-set-property! timing 'measureStartNow #t)))))

% \nibar "|" puts a barline anywhere, even in the middle of a bar, and starts counting beats
% again after it. LilyPond's own \bar only draws the line.
%
% The name: probably "number-increasing bar", but that's a guess, and Adam hasn't confirmed it.
% It comes from Adam's library, and has been here since the first commit, in 2014, without an
% explanation. There it did two things: \bar, and then a helper called \increaseBarNumber, which
% is now part of \nibar. If you know what it stands for, please correct this.
%
% What it does to the bar number depends on the barline:
%   "|", "||" and others   a new number
%   "!" (dotted)           a new number if the usul is at least as long as long-usul, above
%   ""  (invisible)        no new number
% In Adam's original, all of them started a new number.
%
% Because the beats start again, a bar check (|) at the end of the whole cycle fails after a
% dotted \nibar. \dottedBars, below, numbers the sections in the same way and keeps the checks.
nibar =
#(define-music-function (type) (string?)
   (define (start-counting-again context)
     (define (set name value)
       (ly:context-set-property!
        (ly:context-property-where-defined context name) name value))
     (define (add-one name)
       (set name (1+ (ly:context-property context name))))
     (let ((position (ly:context-property context 'measurePosition)))
       (if (< 0 (ly:moment-main-numerator position))
           (begin
            (add-one 'internalBarNumber)
            (if (new-number? context type) (add-bar-number context))
            (set 'measurePosition
                 (ly:make-moment 0 1
                   (ly:moment-grace-numerator position)
                   (ly:moment-grace-denominator position)))))))
   #{ \bar $type \applyContext #start-counting-again #})

% The barlines of one cycle: \usulBars 4 6,4,4 is a dotted barline after 6 and after 4
% more quarter notes, and a full one at the end.
usulBars =
#(define-music-function (unit groups) (index? number-list?)
   (define (group beats type)
     #{ \skip $(ly:make-duration (ly:intlog2 unit) 0 beats) \nibar $type #})
   (make-sequential-music
    (append (map (lambda (beats) (group beats "!")) (drop-right groups 1))
            (list (group (last groups) "|")))))

% A dotted barline that doesn't start counting beats again, unlike \nibar, so that bar checks at
% the end of the cycle still work. An accidental lasts only as far as the next one.
dottedLine = {
  \bar "!"
  \context Staff \applyContext
  #(lambda (context)
     (if (new-number? context "!") (add-bar-number context))
     (ly:context-set-property! context 'localAlterations
                               (ly:context-property context 'keyAlterations)))
}

% The dotted barlines of one cycle, with the same numbers as \usulBars. The full barline at
% the end comes from the time signature.
dottedBars =
#(define-music-function (unit groups) (index? number-list?)
   (define (skip beats) #{ \skip $(ly:make-duration (ly:intlog2 unit) 0 beats) #})
   (make-sequential-music
    (append (append-map (lambda (beats) (list (skip beats) dottedLine)) (drop-right groups 1))
            (list (skip (last groups))))))

%%%%%%%%%% Kudüm

% The two drums, as note names: kdl is the low one, for düm, and kdh the high one, for tek.
drumPitchNames = #'((kdl . loconga) (kdh . hiconga))

% A stroke on the low drum has its stem up, and every other one down.
#(define (kudum-stem-direction stem)
   (let ((heads (ly:grob-array->list (ly:grob-object stem 'note-heads))))
     (if (every (lambda (head) (positive? (ly:grob-property head 'staff-position))) heads)
         UP
         DOWN)))

% A staff with a line for each drum: \new DrumStaff { \kudumstaff \drummode { ... } }
kudumstaff = {
  \set DrumStaff.drumStyleTable =
  #(alist->hash-table '((loconga default #f 4) (hiconga default #f -4)))
  \clef percussion
  \override Staff.StaffSymbol.line-positions = #'(4 -4)
  \override Staff.TimeSignature.break-visibility = #end-of-line-invisible
  \override NoteHead.font-size = #-1
  \override Stem.length = #7
  \override Stem.direction = #kudum-stem-direction
  \autoBeamOff
}

% Goes after \kudumstaff, to leave the syllables out.
noSyllables = \omit TextScript

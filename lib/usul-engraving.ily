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

% The beams of an usul, in a note value other than the beat of its time signature:
% \beatGroups 1/8 2,1,2,2,2,1 counts in eighths, also in 5/4. Goes after \time.
beatGroups =
#(define-music-function (note groups) (fraction? number-list?)
   #{
     \set Timing.beatBase = #(/ (car note) (cdr note))
     \set Timing.beatStructure = #groups
     \set Timing.beamExceptions = #'()
   #})

% Beams that never go past a quarter note, whatever the time signature counts in. There are
% enough beats for the longest usul, Zencîr. Goes after \time.
quarterBeams = {
  \set Timing.beatBase = #1/4
  \set Timing.beatStructure = #(make-list 120 1)
  \set Timing.beamExceptions = #'()
}

%%%%%%%%%% Time signatures

% The same usul can be written in several time signatures. Each one has its own line:
%
%   \usulTime AksakSemai 10/8 2,1,2,2,2,1
%   \usulTime AksakSemai 5/4 \beatGroups 1/8 2,1,2,2,2,1
%   \usulTime DevriKebir 14/2 \quarterBeams
%
% The numbers are how to group the beams. LilyPond counts them in beats of that time
% signature, eighths in 10/8 but quarters in 5/4, unless \beatGroups says otherwise.
#(define usul-times '())

usulTime =
#(define-void-function (name signature beams)
   (symbol? fraction? (lambda (beams) (or (number-list? beams) (ly:music? beams))))
   (set! usul-times (acons (cons name signature) beams usul-times)))

% \usul AksakSemai 5/4 is the time signature and beams of an usul. It's an error if the usul
% has no such time signature.
usul =
#(define-music-function (name signature) (symbol? fraction?)
   (let ((beams (assoc-ref usul-times (cons name signature))))
     (cond
      ((ly:music? beams) #{ \time #signature #(ly:music-deep-copy beams) #})
      (beams #{ \time #beams #signature #})
      (else
       (let ((known (filter-map
                     (lambda (entry)
                       (and (eq? name (caar entry))
                            (format #f "~a/~a" (cadar entry) (cddar entry))))
                     (reverse usul-times))))
         (ly:parser-error
          (format #f "The usul ~a has no time signature ~a/~a, only: ~a"
                  name (car signature) (cdr signature) (string-join known ", "))
          (*location*))
         #{ \time #signature #})))))

%%%%%%%%%% Barlines

% The full barlines come from \time. These are the dotted ones, inside an usul.

% In a long usul, every section gets a bar number, so that they are easy to count. This is how
% long the usul has to be, 16/4. In a shorter one, only whole bars get a number.
#(define long-usul 16/4)

% Starts a new bar number inside a bar. With measureStartNow, a number at the start of a line
% isn't in brackets. It also shows that another staff has counted this barline already.
#(define (add-bar-number context)
   (let ((timing (ly:context-property-where-defined context 'currentBarNumber)))
     (unless (eq? #t (ly:context-property context 'measureStartNow))
       (ly:context-set-property! timing 'currentBarNumber
                                 (1+ (ly:context-property context 'currentBarNumber)))
       (ly:context-set-property! timing 'measureStartNow #t))))

#(define (reset-accidentals context)
   (ly:context-set-property! context 'localAlterations
                             (ly:context-property context 'keyAlterations)))

% The accidentals so far in the bar no longer count, as after a barline. \dottedLine does this
% by itself.
forgetAccidentals = \context Staff \applyContext #reset-accidentals

% One dotted barline. The bar goes on, so bar checks (|) at the end of the cycle still work. An
% accidental lasts only as far as the next dotted barline.
dottedLine = {
  \bar "!"
  \context Staff \applyContext
  #(lambda (context)
     (when (>= (ly:context-property context 'measureLength) long-usul)
       (add-bar-number context))
     (reset-accidentals context))
}

% The dotted barlines of one cycle: \dottedBars 4 6,4,4 has one after 6 quarter notes and one
% after 4 more. The helpers in usul-notation.ily, such as \SakilBars, are made with it.
%
% When a second ending replaces only the end of a cycle, put \partial before it, with its length.
% Otherwise LilyPond takes it for the start of a new cycle.
%
% This replaces \nibar, from Adam's library. It drew any barline anywhere, added one to the bar
% number and started counting beats again, so bar checks failed after it. The name was never
% explained. It was probably short for "number-increasing bar", because it called a helper named
% \increaseBarNumber. To convert an old score, use the usul's helper or \dottedBars for
% \nibar "!", nothing for \nibar "|" at the end of a cycle, and \partial for a short ending.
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

% A staff with a line for each drum: \new DrumStaff { \kudumStaff \drummode { ... } }
kudumStaff = {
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

% Goes after \kudumStaff, to leave the syllables out.
noSyllables = \omit TextScript

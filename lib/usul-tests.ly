%% Tests of the usuls. `bazel build //...` runs them, and fails if one of them does.
%%
%% The framework is SRFI-64, which comes with LilyPond. (test-equal "name" expected actual)
%% is one test, and a test-group puts its name in front of the tests in it.

\version "2.26.0"

\include "lib/usul-engraving.ily"
\include "lib/usul-notation.ily"

#(use-modules (srfi srfi-64))

%%%%%%%%%% Reporting

% SRFI-64 lists every test that passes, and doesn't stop the build when one fails. This prints
% only the ones that go wrong. The end of this file stops the build.
#(define problems 0)

#(define (report runner)
   (define (show label key)
     (let ((value (test-result-ref runner key)))
       (when value (format (current-error-port) "  ~a ~s\n" label value))))
   (unless (memq (test-result-kind runner) '(pass xfail))
     (set! problems (1+ problems))
     (format (current-error-port) "\n~a: ~a\n"
             (string-join (test-runner-group-path runner) ", ") (test-runner-test-name runner))
     (when (eq? (test-result-kind runner) 'xpass)
       (format (current-error-port) "  passes now, so take out its test-expect-fail\n"))
     (show "expected:" 'expected-value)
     (show "but got: " 'actual-value)
     (show "error:   " 'actual-error)))

#(let ((runner (test-runner-null)))
   (test-runner-on-test-end! runner report)
   (test-runner-current runner))

%%%%%%%%%% Reading music

% Its length in whole notes: 26/8 is 13/4.
#(define (music-length music)
   (ly:moment-main (ly:music-length music)))

% The time signature in the music, as a pair such as (26 . 8), or #f.
#(define (time-signature music)
   (let ((found (extract-named-music music 'ReferenceTimeSignatureMusic)))
     (and (pair? found) (ly:music-property (first found) 'time-signature))))

#(define (bar-length time)
   (/ (car time) (cdr time)))

% What the music sets a property to, or the default if it doesn't.
#(define (setting music property default)
   (let ((found (filter (lambda (set) (eq? property (ly:music-property set 'symbol)))
                        (extract-named-music music 'PropertySet))))
     (if (pair? found) (ly:music-property (last found) 'value) default)))

% Where the dotted barlines are, in whole notes from the start.
#(define (dotted-barlines music)
   (let ((now 0) (found '()))
     (for-each
      (lambda (event)
        (if (eq? 'BarEvent (ly:music-property event 'name))
            (set! found (cons now found))
            (set! now (+ now (music-length event)))))
      ; s4 is a SkipEvent, but \skip 4 is SkipMusic.
      (extract-named-music music '(SkipEvent SkipMusic BarEvent)))
     (reverse found)))

%%%%%%%%%% Every usul

% All the music that usul-notation.ily defines, by name.
#(define library
   (let ((found '()))
     (module-for-each
      (lambda (name variable)
        (if (and (variable-bound? variable) (ly:music? (variable-ref variable)))
            (set! found (acons (symbol->string name) (variable-ref variable) found))))
      (current-module))
     (sort found (lambda (a b) (string<? (car a) (car b))))))

% The names with a time signature: the usuls.
#(define usuls
   (filter (lambda (entry) (time-signature (cdr entry))) library))

% How long a bar of the usul can be. Remel is 28/2 and RemelFour is 28/4, and a pattern can be
% for either of them.
#(define (usul-lengths usul)
   (filter-map
    (lambda (ending)
      (let ((music (assoc-ref usuls (string-append usul ending))))
        (and music (bar-length (time-signature music)))))
    '("" "Four" "Eight")))

% Tests how long each pattern of those kinds is. DevriKebirVelveleTwo is for DevriKebir. The
% patterns can be in note values that are as many times shorter as one of the divisors.
#(define (test-pattern-lengths kinds divisors)
   (for-each
    (lambda (entry)
      (let* ((name (car entry))
             (end (any (lambda (kind) (string-contains name kind)) kinds))
             (usul (and end (string-take name end))))
        ; Çifte Sofyan has no time signature here.
        (when (and usul (not (string=? usul "CifteSofyan")))
          ; The time signature is 28/4, but the patterns last 56/4, as the usul page says.
          (when (string=? usul "MuzaafDevriKebir") (test-expect-fail 1))
          (let ((length (music-length (cdr entry)))
                (allowed (append-map
                          (lambda (whole) (map (lambda (divisor) (/ whole divisor)) divisors))
                          (usul-lengths usul))))
            ; When it's wrong, this shows every length that would be right.
            (test-equal name (if (memv length allowed) length allowed) length)))))
    library))

% Where the beams of an usul can end, in whole notes, for one bar. LilyPond starts
% beatStructure again when it's shorter than the bar.
#(define (beam-ends usul)
   (let* ((time (time-signature usul))
          (beat (setting usul 'beatBase (/ 1 (cdr time)))))
     (let loop ((ends '(0)) (beats (apply circular-list (setting usul 'beatStructure '(1)))))
       (if (>= (first ends) (bar-length time))
           (reverse ends)
           (loop (cons (+ (first ends) (* beat (car beats))) ends) (cdr beats))))))

#(test-begin "usuls")

% Otherwise a change in LilyPond could leave nothing to test, and everything would pass.
#(test-assert "there are usuls to test" (> (length usuls) 50))

#(test-group "a beam can end where the bar does"
   (for-each
    (lambda (entry)
      (test-equal (car entry)
        (bar-length (time-signature (cdr entry)))
        (last (beam-ends (cdr entry)))))
    usuls))

#(test-group "\\beamGroups fills the bar"
   (for-each
    (lambda (entry)
      (let ((exceptions (setting (cdr entry) 'beamExceptions '())))
        (when (pair? exceptions)
          (for-each
           (lambda (groups)
             (test-equal (car entry)
               (bar-length (time-signature (cdr entry)))
               (* (bar-length (car groups)) (apply + (cdr groups)))))
           (assq-ref exceptions 'end)))))
    usuls))

% Darbeyn changes its time signature in the middle.
#(for-each
  (lambda (entry)
    (let ((name (car entry))
          (bars (assoc-ref library (string-append (car entry) "Bars"))))
      (when (and bars (not (string=? name "Darbeyn")))
        (test-group name
          (test-equal "Bars is as long as the time signature"
            (bar-length (time-signature (cdr entry)))
            (music-length bars))
          (test-equal "dotted barlines where no beam can end"
            '()
            (lset-difference = (dotted-barlines bars) (beam-ends (cdr entry))))))))
  usuls)

#(test-group "a pattern lasts one bar"
   (test-pattern-lengths '("Pattern" "Velvele") '(1)))

#(test-group "a pattern of Kantemir's lasts one bar, half or a quarter"
   (test-pattern-lengths '("Kantemir") '(1 2 4)))

#(test-end "usuls")

%%%%%%%%%% The functions in usul-engraving.ily

#(test-begin "usul-engraving.ily")

#(test-group "\\dottedBars"
   (test-equal "is as long as its groups together"
     14/4 (music-length #{ \dottedBars 4 6,4,4 #}))
   (test-equal "has a barline after each group but the last"
     '(6/4 10/4) (dotted-barlines #{ \dottedBars 4 6,4,4 #}))
   (test-equal "counts in the note value it's given"
     '(5/8) (dotted-barlines #{ \dottedBars 8 5,4 #}))
   (test-equal "has no barline for a single group"
     '() (dotted-barlines #{ \dottedBars 4 4 #})))

#(test-equal "\\beamGroups sets the groups for one note value"
   '((end . (((1 . 16) . (4 4 2)))))
   (setting #{ \beamGroups 1/16 4,4,2 #} 'beamExceptions #f))

#(test-end "usul-engraving.ily")

%%%%%%%%%% The result

#(when (positive? problems)
   (force-output (current-error-port))
   (ly:error "~a of the usul tests failed" problems))

% Bazel expects a PDF.
\markup "The usul tests passed."

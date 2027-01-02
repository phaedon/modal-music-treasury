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

% Where each of the groups ends, in whole notes, for groups counted in some beat.
#(define (group-ends beat groups)
   (let loop ((now 0) (groups groups) (ends '()))
     (if (null? groups)
         (reverse ends)
         (let ((end (+ now (* beat (car groups)))))
           (loop end (cdr groups) (cons end ends))))))

%%%%%%%%%% Every usul

% Everything that usul-notation.ily defines under a name with a capital, by name.
#(define library
   (let ((found '()))
     (module-for-each
      (lambda (name variable)
        (let ((name (symbol->string name)))
          (if (and (variable-bound? variable) (char-upper-case? (string-ref name 0)))
              (set! found (acons name (variable-ref variable) found)))))
      (current-module))
     (sort found (lambda (a b) (string<? (car a) (car b))))))

% The names that \usul takes.
#(define usuls
   (filter (lambda (entry) (and (pair? (cdr entry)) (usul-pattern? (cdr entry)))) library))

% How many beats a grouping has, with or without inner parentheses.
#(define (beats grouping)
   (apply + (if (pair? (car grouping)) (apply append grouping) grouping)))

% The time signatures to test an usul in: each that it has a grouping for, and its own number of
% beats in quarters and eighths.
#(define (times usul)
   (define (plain grouping) (list (cons (beats grouping) 4) (cons (beats grouping) 8)))
   (if (optionally-grouped-beat-structure? usul)
       (plain usul)
       (append-map
        (lambda (version)
          (if (eq? 'else (car version)) (plain (cdr version)) (list (car version))))
        usul)))

% A pattern made with \usulPattern is a function, which fits it to the last \usul.
#(define (pattern-music pattern)
   (if (ly:music? pattern) pattern #{ #(pattern) #}))

#(define (power-of-two? x)
   (cond ((= x 1) #t)
         ((> x 1) (and (integer? x) (even? x) (power-of-two? (/ x 2))))
         (else (and (positive? x) (power-of-two? (/ x))))))

% These have no grouping of their own. They're patterns for another usul.
#(define same-usul '(("AgirCenber" . "Cenber") ("AgirSakil" . "Sakil") ("CifteSofyan" . "Aksak")))

% The patterns of those kinds, each with its usul: DevriKebirVelveleTwo is for DevriKebir.
#(define (patterns kinds)
   (filter-map
    (lambda (entry)
      (let* ((name (car entry))
             (end (any (lambda (kind) (string-contains name kind)) kinds))
             (usul (and end (string-take name end))))
        (and usul (list name (cdr entry) (or (assoc-ref same-usul usul) usul)))))
    library))

#(test-begin "usuls")

% Otherwise a change in LilyPond could leave nothing to test, and everything would pass.
#(test-assert "there are usuls to test" (> (length usuls) 50))
#(test-assert "there are patterns to test" (> (length (patterns '("Pattern" "Velvele"))) 80))

#(for-each
  (lambda (entry)
    (for-each
     (lambda (time)
       (let* ((music #{ \usul $(cdr entry) $time #})
              (beat (setting music 'beatBase #f))
              (ends (group-ends beat (setting music 'beatStructure '())))
              (sections (group-ends beat (setting music 'submeasureStructure '()))))
         (test-group (format #f "~a ~a/~a" (car entry) (car time) (cdr time))
           (test-equal "has that time signature" time (time-signature music))
           (test-equal "a beam can end where the bar does" (bar-length time) (last ends))
           (test-equal "the last section ends where the bar does" (bar-length time) (last sections))
           (test-equal "dotted barlines only where a beam can end"
             '() (lset-difference = sections ends)))))
     (times (cdr entry))))
  usuls)

% In the usul's own number of beats, as quarters and eighths. Muzaaf Devr-i Kebîr has no grouping
% here, and is two bars of Devr-i Kebîr. See below.
#(test-group "a pattern lasts one bar"
   (for-each
    (lambda (entry)
      (let ((usul (assoc-ref usuls (third entry))))
        (unless (string=? (third entry) "MuzaafDevriKebir")
          (test-assert (string-append (first entry) " has an usul") usul)
          (for-each
           (lambda (time)
             #{ \usul $usul $time #}
             (test-equal (format #f "~a in ~a/~a" (first entry) (car time) (cdr time))
               (bar-length time) (music-length (pattern-music (second entry)))))
           (times usul)))))
    (patterns '("Pattern" "Velvele"))))

#(test-group "a pattern for more than one cycle"
   (for-each
    (lambda (entry)
      (test-equal (first entry) 56/4
        (music-length (pattern-music (second entry)))))
    (filter (lambda (entry) (string=? (third entry) "MuzaafDevriKebir"))
            (patterns '("Velvele")))))

% In 12/8 the pattern keeps the note values that it has in 6/8, and isn't stretched over the bar.
#(test-group "a bar of 12/8 has two cycles of Yürük Semâî"
   (define (lengths pattern)
     (map music-length (extract-named-music (pattern-music pattern) 'NoteEvent)))
   (for-each
    (lambda (entry)
      (let* ((usul (assoc-ref usuls "YurukSemai"))
             (one (begin #{ \usul $usul 6/8 #} (lengths (second entry))))
             (two (begin #{ \usul $usul 12/8 #} (lengths (second entry)))))
        (test-equal (first entry) (append one one) two)))
    (filter (lambda (entry) (string=? (third entry) "YurukSemai"))
            (patterns '("Pattern" "Velvele")))))

#(test-group "a pattern of Kantemir's fits the usul in other note values"
   (for-each
    (lambda (entry)
      (let ((usul (assoc-ref usuls (third entry))))
        (test-assert (first entry)
          (power-of-two? (/ (music-length (pattern-music (second entry)))
                            (bar-length (last (times usul))))))))
    (patterns '("Kantemir"))))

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

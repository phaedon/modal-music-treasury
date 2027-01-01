%% Read before the score, only in the editor. It links every note and rest on the page to its
%% place in the source.
%%
%% LilyPond's fast SVG output has no links. So each note head and rest gets a color of its
%% own, too close to black to see, and the log says which one has which color. Accidentals get the
%% color of their note, plus one in blue.

\version "2.26.0"

#(define editor-note-count 0)
#(define editor-note-colors (make-hash-table))

#(define (editor-log . items)
   (display (string-join (cons "@editor" (map (lambda (x) (format #f "~a" x)) items)) " "))
   (newline))

#(define (editor-event-color event extra)
   (let ((index (or (hashq-ref editor-note-colors event)
                    (begin
                     (set! editor-note-count (1+ editor-note-count))
                     (hashq-set! editor-note-colors event editor-note-count)
                     editor-note-count))))
     ;; Red and green hold five bits each, and blue holds two more, then the extra bit.
     (list (/ (logand index 31) 255.0)
           (/ (logand (ash index -5) 31) 255.0)
           (/ (+ 16 extra (* 2 (logand (ash index -10) 7))) 255.0))))

% LilyPond 2.26 has a bug in its Cairo output, which the editor uses: glyphs that should be above
% the baseline are as far below it, and the other way round. That moves most dots and letters of
% Ottoman text. So this turns these offsets round first. Once LilyPond is corrected, that would make
% them wrong again, so another version stops here until someone has looked. The PDFs don't use Cairo.
#(if (not (equal? (ly:version) '(2 26 0)))
     (ly:error "This is LilyPond ~a. Look at Ottoman text in the editor without flip-glyph-offsets in editor/settings.ily. If the dots are right, remove it, with page-post-process and this check. If not, change the version in this check."
               (lilypond-version)))
#(define (flip-glyph-offsets expr)
   (cond
    ((not (pair? expr)) expr)
    ((eq? (car expr) 'glyph-string)
     (map (lambda (part)
            ;; Of the arguments, only the list of glyphs has lists of six.
            (if (and (pair? part) (pair? (car part)) (list? (car part)) (= (length (car part)) 6))
                (map (lambda (glyph)
                       (append (take glyph 3) (list (- (fourth glyph))) (drop glyph 4)))
                     part)
                part))
          expr))
    (else (cons (flip-glyph-offsets (car expr)) (flip-glyph-offsets (cdr expr))))))

\paper {
  page-post-process =
  #(lambda (layout pages)
     (for-each
      (lambda (page)
        (let ((stencil ((@ (lily page) page-stencil) page)))
          (ly:prob-set-property! page 'stencil
            (ly:make-stencil (flip-glyph-offsets (ly:stencil-expr stencil))
                             (ly:stencil-extent stencil X)
                             (ly:stencil-extent stencil Y)))))
      pages))
}

% Highlight the doubtful places. See lib/questions.ily.
#(define showQuestions #t)

% Once the music has been read, the log lists the questions in the order of the score: which
% \question in the source each one is, counted from 0, and its bars.
#(let ((print-book toplevel-book-handler))
   (set! toplevel-book-handler
         (lambda (book)
           (print-book book)
           (for-each
            (lambda (question) (apply editor-log "question" (car question) (reverse (cdr question))))
            (reverse (module-ref (current-module) 'questions-in-score '()))))))

#(define ((editor-place-color kind) grob)
   (let* ((event (event-cause grob))
          (origin (and event (ly:event-property event 'origin)))
          (place (and (ly:input-location? origin) (ly:input-file-line-char-column origin))))
     (if place
         (let ((color (editor-event-color event 0)))
           (editor-log kind (hashq-ref editor-note-colors event)
             (second place) (third place)
             (exact->inexact (ly:moment-main (grob::when grob)))
             (* (ly:output-def-lookup (ly:grob-layout grob) 'output-scale)
                (ly:staff-symbol-staff-space grob))
             (first place))
           color)
         black)))

#(define (editor-accidental-color grob)
   (let ((event (event-cause grob)))
     (if event (editor-event-color event 1) black)))

% The names of the notes that the key signature alters.
#(define (editor-key-color grob)
   (apply editor-log "key" (exact->inexact (ly:moment-main (grob::when grob)))
     (filter-map
      (lambda (entry)
        (let* ((step (if (pair? (car entry)) (cdar entry) (car entry)))
               (alteration (if (pair? (cdr entry)) (cadr entry) (cdr entry)))
               (name (find (lambda (n)
                             (and (= (ly:pitch-notename (cdr n)) step)
                                  (= (ly:pitch-alteration (cdr n)) alteration)))
                       pitchnames)))
          (and name (car name))))
      (ly:grob-property grob 'alteration-alist '())))
   black)

\layout {
  \context {
    \Score
    \override NoteHead.color = #(editor-place-color "note")
    \override Rest.color = #(editor-place-color "rest")
    \override MultiMeasureRest.color = #(editor-place-color "rest")
    \override Accidental.color = #editor-accidental-color
    \override KeySignature.color = #editor-key-color
  }
}

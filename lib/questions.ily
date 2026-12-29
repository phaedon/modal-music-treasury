%% Doubtful places in a score, for whoever checks it against the source.

\version "2.26.0"

% Put a question before the note that it's about. Braces take in more than one note:
%
%   \question "Source 2.8: the sign is faded, could be sharp" d4
%   \question "Source 1.2: faint marks could be a tie" { c8 c }
%
% This prints nothing and never moves the music. Only when showQuestions is defined before the
% score, as Bazel does for NAME_questions.pdf, are the notes highlighted and numbered, with a list
% of the questions at the end. The numbers follow the order in the score. A question in a passage
% that is used again has the same number each time.

#(define question-ink (rgb-color 0.7 0.2 0))
#(define question-paper (rgb-color 1 0.86 0.35))

% The text of every \question in the file, and then what is known once the music has been read:
% those that are in the score, each with its bars. The last one is first in both lists.
% A question is known by its place in the file, because LilyPond copies lists inside music.
#(define question-texts '())
#(define questions-in-score '())

#(define ((note-question place) grob origin context)
   (if (eq? (grob::name grob) 'TextScript)
       (let ((bar (ly:context-property context 'currentBarNumber))
             (bars (or (assv-ref questions-in-score place) '())))
         (if (not (memv bar bars))
             (set! questions-in-score
                   (assv-set! questions-in-score place (cons bar bars)))))))

% Only for when the pages are made, after all of the music has been read.
#(define (question-number place)
   (number->string (length (member place (map car questions-in-score)))))

#(define-markup-command (question-label layout props place) (index?)
   (interpret-markup layout props
     #{ \markup \with-color #question-ink \sans \bold \fontsize #-1 #(question-number place) #}))

question =
#(define-music-function (text music) (string? ly:music?)
   (if (defined? 'showQuestions)
       (let ((place (length question-texts)))
         (set! question-texts (cons text question-texts))
         #{
           \staffHighlight #question-paper
           <>-\tweak extra-spacing-width #'(+inf.0 . -inf.0)
             ^\markup \question-label #place
           \applyOutput Voice #(note-question place)
           #music
           \stopStaffHighlight
         #})
       music))

% Only in scores that have questions: the editor defines showQuestions for all of them.
#(define-markup-command (question-warning layout props) ()
   (interpret-markup layout props
     (if (null? question-texts)
         empty-markup
         #{
           \markup \with-dimensions #'(0 . 0) #'(0 . 0)
           \with-color #question-ink \sans \abs-fontsize #9
           "For checking only. Yellow marks known doubts. The other notes may be wrong too."
         #})))

#(define (question-entry place)
   (let ((bars (reverse (assv-ref questions-in-score place))))
     #{
       \markup \column {
         % Without ligatures, tools/list_questions.py can read it.
         \override #'(font-features . ("liga 0")) \wordwrap {
           \with-color #question-ink \sans \bold #(string-append (question-number place) ".")
           \bold #(format #f "~a ~a:" (if (null? (cdr bars)) "Bar" "Bars")
                    (string-join (map number->string bars) ", "))
           #@(string-split (list-ref (reverse question-texts) place) #\space)
         }
         \vspace #0.4
       }
     #}))

#(define-markup-list-command (list-questions layout props) ()
   (interpret-markup-list layout props
     (cons #{ \markup \column { \vspace #1 \bold "Questions" \vspace #0.5 } #}
           (map question-entry (reverse (map car questions-in-score))))))

\paper {
  % The warning takes up no room, so that it never moves the music.
  oddHeaderMarkup =
  #(if (defined? 'showQuestions)
       #{ \markup \combine \oddHeaderMarkup \question-warning #}
       oddHeaderMarkup)
  evenHeaderMarkup = \oddHeaderMarkup
}

% The list goes on a page of its own, after the last score of the book.
#(if (defined? 'showQuestions)
     (let ((print-book toplevel-book-handler))
       (set! toplevel-book-handler
             (lambda (book)
               (if (pair? question-texts)
                   (begin
                    (ly:book-add-score! book
                      (ly:make-page-permission-marker 'page-break-permission 'force))
                    (ly:book-add-score! book #{ \markuplist \list-questions #})))
               (print-book book)))))

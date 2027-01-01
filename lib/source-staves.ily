%% Where each passage is in the source, so that a reader can compare the two.

\version "2.26.0"

% Put a mark before the first note of every staff of the source, even in the middle of a bar, and at
% the start of every variable with notes. It names the page and the staff, counted from the top:
%
%   \sourceStaff "2.3" c4 d e f |
%
% For the photos in manuscripts/, the page is the number in the book, as in "24.3".
%
% In Byzantine notation a staff is a line of neumes, and "2.3:7" is the seventh sign of that line. That is
% needed only if a correction gives the notes before it another number than the signs have.
%
% It counts until the next mark in the same variable. For notes that the source doesn't have,
% write \sourceStaff "none". It prints nothing and never moves the music.

#(use-modules (ice-9 regex))

sourceStaff =
#(define-void-function (staff) (string?)
   (if (not (or (string=? staff "none")
                (string-match "^[1-9][0-9]*\\.[1-9][0-9]*(:[1-9][0-9]*)?$" staff)))
       (ly:input-warning (*location*)
         "\\sourceStaff needs a page and a staff, such as \"2.3\", or \"none\", not ~s" staff)))

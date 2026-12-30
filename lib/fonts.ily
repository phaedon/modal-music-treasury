%% The fonts in fonts/. Scores can use Dragomuse Rik'a by name; see the README in its folder.
%% Greek text gets its fonts by itself, as set below.

\version "2.26.0"

% Looks for a font wherever LilyPond looks for included files. Returns whether it's there. The
% score editor on the website doesn't have the fonts, so Ottoman text looks wrong there, and Greek
% text stays in the font of the rest.
#(define (add-font file)
   (let ((font (ly:find-file file)))
     (if font (ly:font-config-add-directory (dirname font)))
     (->bool font)))

#(add-font "fonts/dragomuse-rika/DragomuseRika-Regular.ttf")
#(define have-greek-fonts
   (let ((didot (add-font "fonts/gfs-didot-classic/GFSDidot_Classic.otf"))
         (solomos (add-font "fonts/gfs-solomos/GFSSolomos.otf")))
     (and didot solomos)))

%% Greek text
%%
%% Every string is searched for Greek, which is printed in the font named by greek-font, a
%% setting of \paper and \layout: GFS Didot Classic in the music and small print, and GFS Solomos
%% in titles and in the poem under the music. #f leaves it in the font of the rest. To change it
%% for some text:
%%
%%   \markup \override #'(greek-font . "GFS DidotClassic") { … }

% The letters of both fonts are small, so this makes them as tall as those of the Latin font.
#(define greek-font-size 1.5)

#(define (greek-letter? c)
   (let ((n (char->integer c)))
     (or (and (<= #x370 n #x3ff) (not (= n #x387)))
         (<= #x1f00 n #x1fff))))

% What can be between or after Greek letters without ending the Greek: spaces, accents that are
% characters of their own, and . , ; ! ' and the Greek semicolon and apostrophe.
#(define (greek-joiner? c)
   (or (string-index " .,;!'" c)
       (let ((n (char->integer c)))
         (or (<= #x300 n #x36f)
             (memv n '(#xb7 #x387 #x2019))))))

% Splits a string into pairs: whether it's Greek, and the text.
#(define (split-greek str)
   (let ((end (string-length str)))
     (let loop ((start 0) (parts '()))
       (let ((first (string-index str greek-letter? start)))
         (if (not first)
             (reverse (if (< start end) (acons #f (substring str start) parts) parts))
             (let* ((other (or (string-index
                                str
                                (lambda (c) (not (or (greek-letter? c) (greek-joiner? c))))
                                first)
                               end))
                    ;; Spaces at the end belong to what follows.
                    (last (1+ (string-rindex str (lambda (c) (not (eqv? c #\space))) first other)))
                    ;; An apostrophe before the first letter is Greek too.
                    (first (if (and (> first start)
                                    (memv (char->integer (string-ref str (1- first))) '(#x27 #x2019)))
                               (1- first)
                               first)))
               (loop last
                     (acons #t (substring str first last)
                            (if (< start first)
                                (acons #f (substring str start first) parts)
                                parts)))))))))

#(define (set-greek layout props str)
   (let ((font (chain-assoc-get 'greek-font props (ly:output-def-lookup layout 'greek-font #f))))
     (if (and have-greek-fonts font (string-index str greek-letter?))
         (make-override-markup '(greek-font . #f)
           (make-concat-markup
            (map (lambda (part)
                   (if (car part)
                       (make-override-markup (cons 'font-name font)
                         (make-fontsize-markup greek-font-size (cdr part)))
                       (cdr part)))
                 (split-greek str))))
         str)))

\paper {
  greek-font = "GFS Solomos"
  property-defaults.string-transformers = #`(,set-greek ,ly:perform-text-replacements)
}
\layout {
  greek-font = "GFS DidotClassic"
}

%% The fonts in fonts/, for scores to use by name. See the README in each font's folder.

\version "2.26.0"

% Looks for the font wherever LilyPond looks for included files. The score editor on the website
% doesn't have it, so the text looks wrong there.
#(let ((font (ly:find-file "fonts/dragomuse-rika/DragomuseRika-Regular.ttf")))
   (if font (ly:font-config-add-directory (dirname font))))

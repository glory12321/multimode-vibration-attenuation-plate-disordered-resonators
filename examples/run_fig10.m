function out=run_fig10(varargin)
% Fixed-count random permutations. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig10','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig10',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig10.png')); end
end

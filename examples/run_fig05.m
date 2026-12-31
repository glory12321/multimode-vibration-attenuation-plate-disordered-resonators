function out=run_fig05(varargin)
% Count sweep. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig05','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig05',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig05.png')); end
end

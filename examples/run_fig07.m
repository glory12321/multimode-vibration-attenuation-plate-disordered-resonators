function out=run_fig07(varargin)
% Spacing sweep. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig07','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig07',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig07.png')); end
end

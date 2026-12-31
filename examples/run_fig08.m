function out=run_fig08(varargin)
% Mass ratio sweep. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig08','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig08',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig08.png')); end
end

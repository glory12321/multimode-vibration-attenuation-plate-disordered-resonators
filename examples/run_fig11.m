function out=run_fig11(varargin)
% Damping sensitivity. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig11','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig11',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig11.png')); end
end

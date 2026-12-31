function out=run_fig02(varargin)
% Periodic chains and reduced oscillators. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig02','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig02',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig02.png')); end
end

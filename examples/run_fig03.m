function out=run_fig03(varargin)
% SM and MIM comparison. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig03','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig03',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig03.png')); end
end

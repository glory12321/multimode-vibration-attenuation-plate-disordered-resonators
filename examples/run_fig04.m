function out=run_fig04(varargin)
% Array sizes. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig04','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig04',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig04.png')); end
end

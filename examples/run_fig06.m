function out=run_fig06(varargin)
% Array spacing. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig06','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig06',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig06.png')); end
end

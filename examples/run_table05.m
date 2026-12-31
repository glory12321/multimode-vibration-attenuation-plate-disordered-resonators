function out=run_table05(varargin)
% Mixed-array peaks. Press Run from the editor.
% To run with fresh PSO designs use reproduce('table05','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('table05',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'table05.png')); end
end

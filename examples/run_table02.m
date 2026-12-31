function out=run_table02(varargin)
% Undamped 2-by-2 eigenfrequencies. Press Run from the editor.
% To run with fresh PSO designs use reproduce('table02','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('table02',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'table02.png')); end
end

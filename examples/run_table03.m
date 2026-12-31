function out=run_table03(varargin)
% Peak response by array size. Press Run from the editor.
% To run with fresh PSO designs use reproduce('table03','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('table03',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'table03.png')); end
end

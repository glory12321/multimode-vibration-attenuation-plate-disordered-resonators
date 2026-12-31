function out=run_table01(varargin)
% Bare plate eigenfrequencies. Press Run from the editor.
% To run with fresh PSO designs use reproduce('table01','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('table01',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'table01.png')); end
end

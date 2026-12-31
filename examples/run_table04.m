function out=run_table04(varargin)
% Incremental peak reductions. Press Run from the editor.
% To run with fresh PSO designs use reproduce('table04','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('table04',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'table04.png')); end
end

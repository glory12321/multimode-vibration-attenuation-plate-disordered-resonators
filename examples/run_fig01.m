function out=run_fig01(varargin)
% Conceptual illustration. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig01','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig01',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig01.png')); end
end

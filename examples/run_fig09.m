function out=run_fig09(varargin)
% Four mixed layouts. Press Run from the editor.
% To run with fresh PSO designs use reproduce('fig09','Mode','full') at the root.
prev=path; restore=onCleanup(@()path(prev)); %#ok<NASGU>
addpath(fileparts(fileparts(mfilename('fullpath'))),'-begin');
out=reproduce('fig09',varargin{:});
if usejava('desktop') && nargout==0, open(fullfile(out,'fig09.png')); end
end

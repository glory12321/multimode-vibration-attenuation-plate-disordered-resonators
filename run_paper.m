function out=run_paper(task,varargin)
%RUN_PAPER Route figure or table requests to the data-free numerical pipeline.
%   run_paper('fig09')    Compute all four disordered arrays.
%   run_paper('table03')  Recompute the count study and extract the peaks.
%   run_paper('figures')  Recompute and plot all 11 figures.
if nargin==0, task='all'; end
out=reproduce(task,varargin{:});
end

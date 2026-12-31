function out=run_all_from_scratch(varargin)
%RUN_ALL_FROM_SCRATCH Re-optimize the eight tunings and four layouts by PSO.
%   out = run_all_from_scratch();   % full search and every figure and table
%   out = run_published_cases();    % paper designs, recomputed responses
if ~any(strcmpi(varargin(1:2:end),'Mode'))
    varargin=[{'Mode','full'},varargin];
end
out=reproduce('all',varargin{:});
end

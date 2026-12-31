function out=reproduce(target,varargin)
%REPRODUCE From scratch. Examples:
%   out = reproduce('all');                   % published designs
%   out = reproduce('fig10');                 % regenerate all 2000 permutations
%   out = reproduce('table04');               % includes mass sweep
%   out = reproduce('all','Mode','full');     % independent deterministic PSO
%   out = reproduce('fig09','Mode','quick');  % short PSO trial
% Options: Mode = published/full/quick, Samples = 1..500 per size,
% OutputRoot = parent of a fresh result directory, Config = struct overrides.
if nargin<1, target='all'; end
root=fileparts(mfilename('fullpath'));
ip=inputParser; ip.PartialMatching=false;
addParameter(ip,'Mode','published');
addParameter(ip,'Samples',[]);
addParameter(ip,'OutputRoot',fullfile(root,'results'));
addParameter(ip,'Config',struct(),@(v)isstruct(v)&&isscalar(v));
parse(ip,varargin{:});
opt=ip.Results;
mode=lower(char(opt.Mode));
assert(any(strcmp(mode,{'published','quick','full'})),'Unknown mode.');
target=lower(char(target));
figs=compose('fig%02d',1:11); tabs=compose('table%02d',1:5);
if strcmp(target,'all')
    fi=1:11; ti=1:5;
elseif strcmp(target,'figures')
    fi=1:11; ti=[];
elseif strcmp(target,'tables')
    fi=[]; ti=1:5;
else
    fi=find(strcmp(target,figs)); ti=find(strcmp(target,tabs));
    assert(~isempty(fi)||~isempty(ti),'Use all, figures, tables, fig01..fig11 or table01..table05.');
end
prev=path; stream=rng; restore=onCleanup(@() rollback(prev,stream)); %#ok<NASGU>
addpath(fullfile(root,'matlab','paper'),'-begin');
c=paper_defaults();
fields=fieldnames(opt.Config);
for j=1:numel(fields)
    key=fields{j}; assert(isfield(c,key),'Unknown input field: %s',key);
    c.(key)=opt.Config.(key);
end
if ~isempty(opt.Samples), c.samples=opt.Samples; end
validateattributes(c.samples,{'numeric'},{'scalar','integer','>=',1,'<=',500});
validateattributes(c.order,{'numeric'},{'scalar','integer','>=',2});
assert(all([c.h c.a c.b c.rho c.E c.ks c.penalty c.mu]>0) && c.nu> -1 && c.nu<.5);
assert(numel(c.massLevels)==5 && numel(c.spacing)==5 && all(diff(c.f(:))>0));
assert(numel(c.loadXY)==2 && all(c.loadXY>=0 & c.loadXY<=1));
assert(isequal(size(c.sm),[4 2]) && isequal(size(c.mim),[4 4]));
parent=char(opt.OutputRoot);
if ~isfolder(parent), [ok,msg]=mkdir(parent); assert(ok,'%s',msg); end
[ok,info]=fileattrib(parent); assert(ok && isscalar(info),'Invalid OutputRoot.');
[~,uid]=fileparts(tempname(info.Name));
out=fullfile(info.Name,[target '_' mode '_' uid(end-9:end)]);
assert(~isfolder(out)); [ok,msg]=mkdir(out); assert(ok,'%s',msg);
fprintf('\n%s / %s\nOutput: %s\n',target,mode,out); ticStart=tic;
has=@(n) ismember(n,fi);
if has(1), paper_fig01(out); end
if has(2), paper_fig02(out); end
for k=reshape(intersect(fi,[4 6]),1,[]), paper_arrays(out,k,c); end
needsPlate=~isempty(ti) || any(ismember(fi,[3 5 7 8 9 10 11]));
searched=false;
if needsPlate
    P=paper_plate(c);
    fprintf('Computed first five natural frequencies (Hz):'); fprintf(' %.7f',P.f0); fprintf('\n');
    if ~strcmp(mode,'published') && ~(isempty(intersect(fi,[3 5 7 8 9 10 11])) && isempty(intersect(ti,2:5)))
        [c,~]=paper_search(c,P,out,mode);
        searched=true;
    end
    ids=intersect(ti,[1 2]);
    if ~isempty(ids)
        A=paper_modes(P,c,out,ids);
        for id=ids, paper_table(out,id,A{id},c); end
    end
    for j=[3 5 7 8]
        if has(j) || (j==5 && ismember(3,ti)) || (j==8 && ismember(4,ti))
            fprintf('Calculating sweep for Fig. %d\n',j);
            S=paper_sweeps(P,c,j,out);
            if has(j), paper_sweep_plot(out,j,S,P.f); end
            if j==5 && ismember(3,ti), paper_table(out,3,S.peaks,c); end
            if j==8 && ismember(4,ti), paper_table(out,4,S.peaks,c); end
        end
    end
    if any(ismember(fi,9:11)) || ismember(5,ti)
        L=paper_layout(P,c,out,has(10),has(11));
        for j=reshape(intersect(fi,9:11),1,[]), paper_layout_plot(out,j,P,c,L); end
        if ismember(5,ti), paper_table(out,5,L.peaks,c); end
    end
end
% Export sufficient information to replay the exact input design.
meta=struct('target',target,'mode',mode,'searchExecuted',searched,'matlab',version, ...
    'elapsedSeconds',toc(ticStart),'config',c);
if needsPlate, meta.plateFrequenciesHz=P.f0; end
file=fopen(fullfile(out,'run.json'),'w','n','UTF-8');
assert(file>=0); cleaner=onCleanup(@() fclose(file)); %#ok<NASGU>
fprintf(file,'%s\n',jsonencode(meta,'PrettyPrint',true));
fprintf('Finished %s in %.2f s. Results: %s\n',target,meta.elapsedSeconds,out);
end

function rollback(oldPath,stream)
path(oldPath);
rng(stream);
end

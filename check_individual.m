function folders=check_individual(varargin)
%CHECK_INDIVIDUAL Exercise all 16 entry points using distinct output folders.
%   folders = check_individual();
%   folders = check_individual('Mode','full');  % separate searches for each target
root=fileparts(mfilename('fullpath'));
before=path; restore=onCleanup(@()path(before)); %#ok<NASGU>
addpath(fullfile(root,'examples'),'-begin');
names=[compose('fig%02d',1:11),compose('table%02d',1:5)];
oldDir=pwd; oldPath=path; oldRand=rng;
folders=cell(size(names));
for k=1:numel(names)
    item=names{k}; fprintf('\nTesting entry %s\n',item);
    out=feval(['run_' item],varargin{:});
    assert(strcmp(pwd,oldDir)&&strcmp(path,oldPath)&&isequal(rng,oldRand),'Session changed.');
    assert(isfile(fullfile(out,[item '.png'])) && isfile(fullfile(out,'run.json')));
    if k>11, assert(isfile(fullfile(out,[item '.csv']))); end
    assert(numel(dir(fullfile(out,'*.png')))==1,'Unexpected plot for %s.',item);
    folders{k}=out;
    fprintf('PASS %s\n',item);
end
assert(numel(unique(folders))==16);
fprintf('Passed all 16 individual entry point checks.\n');
end

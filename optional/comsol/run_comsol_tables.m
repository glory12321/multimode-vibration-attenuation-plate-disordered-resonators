function [fb,fc,out,fr]=run_comsol_tables(comsolRoot,outputParent)
%RUN_COMSOL_TABLES Optional Windows COMSOL 6.3 model reconstruction.
%   [fb,fc,out,fr]=run_comsol_tables(comsolRoot) compiles PaperModes.java using
%   the COMSOL installation under comsolRoot (the Multiphysics directory).
%   The comparison follows the archived point-load convention, distinct
%   from the reciprocal attachment forces in the main MATLAB model.
%   fr gives the paired control using the reciprocal sign on the same mesh.
if nargin<1 || isempty(comsolRoot), comsolRoot=getenv('COMSOL_ROOT'); end
assert(ispc && usejava('jvm'),'This optional launcher requires MATLAB with a JVM on Windows.');
assert(~isempty(comsolRoot),'Pass the COMSOL Multiphysics root or set COMSOL_ROOT.');
here=fileparts(mfilename('fullpath'));
if nargin<2 || isempty(outputParent)
    outputParent=fullfile(fileparts(fileparts(here)),'results','comsol');
end
if ~isfolder(outputParent), mkdir(outputParent); end
out=char(java.io.File(tempname(outputParent)).getAbsolutePath());
mkdir(out);
fprintf('COMSOL diagnostic folder: %s\n',out);
root=char(java.io.File(char(comsolRoot)).getAbsolutePath());
javac=fullfile(root,'java','win64','jre','bin','javac.exe');
batch=fullfile(root,'bin','win64','comsolbatch.exe');
assert(isfile(javac) && isfile(batch),'Check the COMSOL installation root and Java compiler.');
copyfile(fullfile(here,'PaperModes.java'),fullfile(out,'PaperModes.java'));
for name={'cfg','csdata','csprefs','cstmp'}, mkdir(fullfile(out,name{1})); end
invoke({javac,'-proc:none','-encoding','UTF-8','-cp',fullfile(root,'apiplugins','*'), ...
    'PaperModes.java'},out,'compile.log');
fprintf('Solving the 3-D solid and the archived-sign attachment model.\n');
invoke({batch,'-np','2','-configuration',fullfile(out,'cfg'),'-data',fullfile(out,'csdata'), ...
    '-prefsdir',fullfile(out,'csprefs'),'-tmpdir',fullfile(out,'cstmp'), ...
    '-inputfile',fullfile(out,'PaperModes.class'),'-batchlog',fullfile(out,'batch.log'), ...
    '-nosave','-nosplash','-consolelog'},out,'console.log');
logText=fileread(fullfile(out,'console.log'));
fb=readseries(logText,'BARE',5);
fc=readseries(logText,'ARCHIVE_SIGN',13);
fr=readseries(logText,'RECIPROCAL',13);
writetable(table((1:5).',fb,'VariableNames',{'Mode','Solid_Hz'}), ...
    fullfile(out,'table01_comsol.csv'));
writetable(table((1:13).',fc,fr,'VariableNames',{'Mode','Solid_ArchivedSign_Hz','Solid_Reciprocal_Hz'}), ...
    fullfile(out,'table02_comsol.csv'));
end

function invoke(args,folder,logName)
% Pass each argument verbatim, including paths with spaces.
a=java.util.ArrayList();
for k=1:numel(args), a.add(java.lang.String(args{k})); end
pb=java.lang.ProcessBuilder(a);
pb.directory(java.io.File(folder));
pb.redirectErrorStream(true);
pb.redirectOutput(java.io.File(fullfile(folder,logName)));
job=pb.start();
status=job.waitFor();
assert(status==0,'Batch task returned %d. See the logs in %s.',status,folder);
end

function y=readseries(s,label,n)
matches=regexp(s,['JOVA,' label ',(\d+),([0-9.eE+-]+)'],'tokens');
y=nan(n,1);
for j=1:numel(matches)
    t=matches{j};
    index=str2double(t{1});
    if index>=1 && index<=n, y(index)=str2double(t{2}); end
end
assert(all(isfinite(y)&y>0) && all(diff(y)>=0), ...
    'Incomplete COMSOL %s eigenfrequencies. Inspect console.log and batch.log.',label);
end

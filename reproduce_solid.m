function out=reproduce_solid(comsolRoot,target,varargin)
%REPRODUCE_SOLID Optional COMSOL cross-check for one or both frequency tables.
%   out = reproduce_solid(comsolRoot,'table02');
%   out = reproduce_solid();   % uses COMSOL_ROOT and generates both
% This always rebuilds the same 3-D mesh and both coupling controls.
if nargin<1, comsolRoot=[]; end
if nargin<2, target='both'; end
target=validatestring(target,{'both','table01','table02'});
root=fileparts(mfilename('fullpath')); old=path; state=rng;
cl=onCleanup(@()restore(old,state)); %#ok<NASGU>
addpath(fullfile(root,'optional','comsol'),fullfile(root,'matlab','paper'),'-begin');
[fb,fc,out,fr]=run_comsol_tables(comsolRoot,varargin{:});
ids=1:2;
if strcmp(target,'table01'), ids=1; elseif strcmp(target,'table02'), ids=2; end
c=paper_defaults(); P=paper_plate(c); A=paper_modes(P,c,out,ids);
for i=ids
    table_figure(i,A{i},fb,fc,fr,out);
end
fprintf('Rebuilt 3-D comparison in %s\n',out);
end

function table_figure(id,Q,fb,fc,fr,out)
headers={'Mode','Fourier (Hz)','MITC4 (Hz)'};
if id==1
    values=[Q fb]; fields={'Solid_Hz'}; headers=[headers {'3-D solid (Hz)'}];
    titleText='Bare cantilever frequencies';
    note='The 3-D model uses the same surface mesh points with all four attachments removed.';
else
    values=[Q fc fr]; fields={'Solid_ArchivedSign_Hz','Solid_Reciprocal_Hz'};
    headers=[headers {'3-D original (Hz)','3-D reciprocal (Hz)'}];
    titleText='Frequencies with four undamped mass-in-mass resonators';
    note='Original and reciprocal refer to the plate load sign. All other 3-D model inputs are identical.';
end
T=array2table(values,'VariableNames',[{'Mode','Theory_Hz','MATLAB_MITC4_Hz'},fields]);
name=fullfile(out,sprintf('table%02d_comparison',id));
writetable(T,[name '.csv']);
N=size(Q,1); height=180+40*N;
fig=figure('Color','w','Visible','off','Units','pixels','Position',[30 30 1200 height]);
cl=onCleanup(@()close(fig)); %#ok<NASGU>
ax=axes(fig,'Position',[0 0 1 1]); hold(ax,'on'); axis(ax,[0 1200 0 height]); axis(ax,'off');
ink=[.07 .14 .23]; accent=[0 .36 .46];
text(ax,38,height-30,sprintf('TABLE  %02d',id),'Color',accent,'FontWeight','bold','FontSize',13);
text(ax,158,height-30,titleText,'Color',ink,'FontWeight','bold','FontSize',16);
x=40+1120*((1:numel(headers))-.5)/numel(headers);
rectangle(ax,'Position',[40 height-100 1120 40],'FaceColor',ink,'EdgeColor','none');
for j=1:numel(headers)
    text(ax,x(j),height-80,headers{j},'Color','w','FontSize',12, ...
        'FontWeight','bold','HorizontalAlignment','center');
end
for row=1:N
    yy=height-100-40*(row-.5);
    if mod(row,2)==0
        rectangle(ax,'Position',[40 yy-20 1120 40],'FaceColor',[.94 .96 .98],'EdgeColor','none');
    end
    for j=1:numel(headers)
        if j==1, fmt='%d'; else, fmt='%.4f'; end
        text(ax,x(j),yy,sprintf(fmt,values(row,j)),'Color',ink,'FontSize',12,'HorizontalAlignment','center');
    end
end
plot(ax,[40 1160],[80 80],'Color',ink);
text(ax,40,40,note,'FontSize',11,'Color',ink);
exportgraphics(fig,[name '.png'],'Resolution',170,'BackgroundColor','white');
end

function restore(p,s)
path(p);
rng(s);
end

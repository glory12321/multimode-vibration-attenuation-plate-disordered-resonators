function paper_table(out,id,A,c)
%PAPER_TABLE Render computed quantities. All CSV files keep numerical precision.
modes={'Mode1','Mode2','Mode3','Mode4','Mode5'};
colNames={'Mode 1','Mode 2','Mode 3','Mode 4','Mode 5'};
switch id
    case {1,2}
        captions={'Natural frequencies of the bare cantilever', ...
                  'Natural frequencies with four undamped MIM resonators'};
        caption=captions{id}; labels={'Mode','Theory (Hz)','MATLAB FEM (Hz)'};
        foot=sprintf('Independent MITC4 calculation on a %d x %d mesh. The published FEM column used COMSOL.',c.femN,c.femN);
        left=compose('%d',A(:,1)); data=A(:,2:3); digits=3;
    case 3
        caption='Target-window peaks by array size';
        labels=[{'Array'},colNames]; digits=6;
        data=A; left=compose('%d x %d',(2:6).',(2:6).');
        foot='Mean free-edge displacement / h. Modes 4 and 5 share the fourth tuning.';
        T=array2table([(2:6).' A],'VariableNames',[{'n_a'},modes]);
    case 4
        caption='Incremental reduction of the target peaks';
        labels=[{'Mass ratio'},colNames]; digits=2;
        % Report both computations. Rounding the inputs is an explicit convention.
        raw=100*(1-A(2:end,:)./A(1:end-1,:));
        B=round(A,6);
        data=100*(1-B(2:end,:)./B(1:end-1,:));
        x=c.massLevels(:);
        left=compose('%.0f%% to %.0f%%',100*x(1:end-1),100*x(2:end));
        names=[{'mu_from','mu_to'},strcat(modes,'_pct')];
        T=array2table([x(1:end-1) x(2:end) data],'VariableNames',names);
        Traw=array2table([x(1:end-1) x(2:end) raw],'VariableNames',names);
        writetable(Traw,fullfile(out,'table04_full_precision.csv'));
        foot='Values in percent, from peaks rounded to six decimals. Full-precision reductions are in a separate CSV.';
    case 5
        caption='Target-window peaks for the four disordered layouts';
        labels=[{'Array'},colNames]; digits=4;
        data=A; left=compose('%d x %d',(3:6).',(3:6).');
        T=array2table([(3:6).' A],'VariableNames',[{'n_a'},modes]);
        foot='The minimum in each mode is emphasized. Values are normalized by plate thickness.';
end
if id>=3
    writetable(T,fullfile(out,sprintf('table%02d.csv',id)));
    fprintf('Table %d\n',id); disp(T);
end
N=size(data,1); C=numel(labels);
height=192+40*N;
fig=figure('Color','w','Visible','off','Units','pixels','Position',[30 30 1120 height]);
cl=onCleanup(@() close(fig)); %#ok<NASGU>
ax=axes(fig,'Position',[0 0 1 1]); hold(ax,'on'); axis(ax,[0 1120 0 height]); axis(ax,'off');
ink=[.07 .14 .23]; accent=[0 .36 .46];
text(ax,39,height-34,sprintf('TABLE  %02d',id),'Color',accent,'FontSize',12,'FontWeight','bold');
text(ax,158,height-34,caption,'FontWeight','bold','FontSize',16,'Color',ink);
y=height-76; width=1040/C; x=40+width*((1:C)-.5);
rectangle(ax,'Position',[40 y-32 1040 44],'FaceColor',ink,'EdgeColor','none');
for j=1:C
    text(ax,x(j),y-10,labels{j},'Color','w','FontSize',11.5,'FontWeight','bold','HorizontalAlignment','center');
end
for i=1:N
    yy=y-32-(i-.5)*40;
    if mod(i,2)==0
        rectangle(ax,'Position',[40 yy-20 1040 40],'FaceColor',[.944 .966 .978],'EdgeColor','none');
    end
    text(ax,x(1),yy,char(left(i)),'Color',ink,'FontSize',11.5,'HorizontalAlignment','center');
    for j=1:C-1
        bold=(id==5 && data(i,j)==min(data(:,j)));
        style='normal'; color=ink;
        if bold, style='bold'; color=accent; end
        text(ax,x(j+1),yy,sprintf('%.*f',digits,data(i,j)),'Color',color, ...
            'FontSize',12,'FontWeight',style,'HorizontalAlignment','center');
    end
end
plot(ax,[40 1080],[84 84],'Color',ink,'LineWidth',1);
text(ax,40,46,foot,'Color',[.25 .32 .37],'FontSize',10.5,'Interpreter','none');
exportgraphics(fig,fullfile(out,sprintf('table%02d.png',id)),'Resolution',170,'BackgroundColor','white');
end

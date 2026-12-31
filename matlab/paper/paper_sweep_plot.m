function paper_sweep_plot(out,id,S,f)
%PAPER_SWEEP_PLOT Plot full bands and close-ups from the current calculation.
ids=[3 5 7 8]; slot=find(id==ids);
heading={'Dissipative SM and MIM resonators','Number of resonators', ...
    'Spacing of the 6 x 6 array','Total attached mass'};
zoom=[0 15;15 30;35 65;60 100];
fullTop=[.50 .10 .10 .10;.50 .20 .10 .10;.50 .40 .10 .10;.50 .40 .50 .50];
zoomTop=[.5 .1 .05 .05;.5 .2 .05 .05;.5 .4 .08 .06;.5 .4 .15 .08];
modes={'(a)  Mode 1','(b)  Mode 2','(c)  Mode 3','(d)  Modes 4 and 5'};
colors=[.28 .32 .39;.05 .37 .72;.86 .26 .11;.04 .55 .45;.59 .30 .69;.82 .53 .04];
fig=figure('Color','w','Visible','off','Units','pixels','Position',[10 10 1500 890]);
cl=onCleanup(@() close(fig)); %#ok<NASGU>
annotation(fig,'textbox',[.04 .922 .92 .063],'String',heading{slot},'Color',[.07 .14 .23], ...
    'FontSize',16,'FontWeight','bold','EdgeColor','none','HorizontalAlignment','center');
for k=1:4
    left=.054+.493*mod(k-1,2); bottom=.577-.397*floor((k-1)/2);
    for j=1:2
        if j==1
            pos=[left bottom .141 .274]; xr=[0 100]; top=fullTop(slot,k); label=modes{k};
        else
            pos=[left+.198 bottom .210 .274]; xr=zoom(k,:); top=zoomTop(slot,k);
            label=sprintf('Detail   %.0f to %.0f Hz',xr);
        end
        ax=axes(fig,'Position',pos); hold(ax,'on');
        if j==1
            rectangle(ax,'Position',[zoom(k,1) 0 diff(zoom(k,:)) min(top,zoomTop(slot,k))], ...
                'EdgeColor',[.52 .62 .69],'LineStyle','--','FaceColor',[.927 .955 .975]);
        end
        y=S.y{k}; H=gobjects(1,size(y,2));
        for i=1:size(y,2)
            style='-'; if i==1, style=':'; elseif i==2 && id==3, style='--'; end
            H(i)=plot(ax,f,y(:,i),style,'LineWidth',1.4,'Color',colors(i,:));
        end
        set(ax,'Box','on','XLim',xr,'YLim',[0 top],'FontSize',10,'GridAlpha',.12,'Layer','top');
        grid(ax,'on'); xlabel(ax,'Frequency (Hz)'); title(ax,label,'FontSize',11);
        if j==1, ylabel(ax,'Mean |w| / h'); end
        if j==2 && k==4
            lg=legend(ax,H,S.labels,'Orientation','horizontal','FontSize',12,'Box','off');
            lg.Units='normalized'; p=lg.Position; lg.Position=[.5-p(3)/2 .039 p(3:4)];
        end
    end
end
exportgraphics(fig,fullfile(out,sprintf('fig%02d.png',id)),'Resolution',160,'BackgroundColor','white');
end

function paper_arrays(out,id,c)
%PAPER_ARRAYS Positions for Figs. 4 and 6, generated from geometry.
fig=figure('Visible','off','Color','w','Units','pixels','Position',[40 40 1310 390]);
cl=onCleanup(@() close(fig)); %#ok<NASGU>
if id==4, titleText='Installation sites by array size'; else, titleText='Centered arrays with a variable pitch'; end
annotation(fig,'textbox',[.05 .865 .9 .12],'String',titleText,'HorizontalAlignment','center', ...
    'Color',[.07 .14 .23],'FontSize',16,'FontWeight','bold','EdgeColor','none');
points=[];
for k=1:5
    if id==4
        n=k+1; s=1; label=sprintf('%d x %d',n,n);
    else
        n=6; s=c.spacing(k); label=sprintf('s = %.1f',s);
    end
    a=.5+((1:n)-(n+1)/2)*s/(n+1);
    [x,y]=meshgrid(a,a); x=x(:); y=y(:);
    ax=axes(fig,'Position',[.043+(k-1)*.194 .19 .145 .54]);
    hold(ax,'on'); axis(ax,'equal'); axis(ax,[0 1 0 1]); box(ax,'on');
    scatter(ax,x,y,43,[.04 .37 .69],'filled');
    plot(ax,[0 0],[0 1],'LineWidth',5,'Color',[.06 .15 .24],'Clipping','off');
    set(ax,'XTick',[0 .5 1],'YTick',[0 .5 1],'FontSize',10);
    title(ax,label,'FontSize',12); xlabel(ax,'x / a');
    if k==1, ylabel(ax,'y / b'); end
    points=[points; n*ones(n*n,1) s*ones(n*n,1) x y]; %#ok<AGROW>
end
writetable(array2table(points,'VariableNames',{'na','spacing','x_over_a','y_over_b'}), ...
    fullfile(out,sprintf('fig%02d_coordinates.csv',id)));
exportgraphics(fig,fullfile(out,sprintf('fig%02d.png',id)),'Resolution',180,'BackgroundColor','white');
end

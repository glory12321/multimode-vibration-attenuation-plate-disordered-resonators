function paper_layout_plot(out,id,P,c,L)
%PAPER_LAYOUT_PLOT Plot computed modal peaks, damping curves or array types.
colors=[.04 .36 .70; .86 .26 .11; .00 .52 .43; .51 .29 .68];
fig=figure('Visible','off','Units','pixels','Color','w','Position',[30 40 1300 800]);
cl=onCleanup(@() close(fig)); %#ok<NASGU>
switch id
    case 9
        symbols={'o','s','d','^'};
        lay=tiledlayout(fig,2,4,'TileSpacing','compact','Padding','compact');
        for k=1:4
            n=k+2; [~,x,y]=paper_sites(P,n,1);
            types=reshape(c.layouts{k}.',[],1);
            ax=nexttile(lay); hold(ax,'on');
            for j=1:4
                ix=(types==j);
                scatter(ax,x(ix),y(ix),55,colors(j,:),symbols{j},'filled','HandleVisibility','off');
            end
            plot(ax,[0 0],[0 1],'LineWidth',6,'Color',[.07 .14 .23],'Clipping','off','HandleVisibility','off');
            axis(ax,'equal'); axis(ax,[0 1 0 1]); box(ax,'on');
            set(ax,'FontSize',11,'XTick',[0 .5 1],'YTick',[0 .5 1]);
            xlabel(ax,'x / a'); ylabel(ax,'y / b');
            title(ax,sprintf('(%c)   %d x %d     J = %.4f',96+k,n,n,max(L.peaks(k,:))));
        end
        ax=nexttile(lay,[1 4]); hold(ax,'on');
        for j=1:4
            scatter(ax,NaN,NaN,50,colors(j,:),symbols{j},'filled','DisplayName',sprintf('Type %d',j));
        end
        plot(ax,P.f,P.bare,':','Color',[.22 .27 .34],'LineWidth',1.35,'DisplayName','Bare plate');
        for k=1:4
            plot(ax,P.f,L.Y(:,k),'LineWidth',1.5,'Color',colors(k,:), ...
                'DisplayName',sprintf('%d x %d',k+2,k+2));
        end
        ylim(ax,[0 max(.5,1.1*max(L.peaks,[],'all'))]);
        axes_style(ax);
        legend(ax,'Location','northoutside','Orientation','horizontal','NumColumns',9,'Box','off','FontSize',11);
    case 10
        set(fig,'Position',[10 10 1510 795]);
        lay=tiledlayout(fig,2,4,'TileSpacing','compact','Padding','compact');
        for r=1:2
            for k=1:4
                ax=nexttile(lay); hold(ax,'on');
                values=L.samples{k};
                ref=[L.peaks(k,:) max(L.peaks(k,:))];
                for j=1:6
                    box_at(ax,j,values(:,j),colors(1,:));
                end
                plot(ax,1:6,ref,'d','LineStyle','none','MarkerSize',6.5, ...
                    'MarkerEdgeColor',[.68 .08 .08],'MarkerFaceColor',[.95 .23 .14]);
                if r==1
                    ylim(ax,[0 max([values(:);ref(:)])*1.08]);
                    title(ax,sprintf('(%c)  %d x %d    N = %d',96+k,k+2,k+2,size(values,1)),'FontSize',12);
                else
                    ylim(ax,[0 .5]);
                end
                set(ax,'XLim',[.45 6.55],'XTick',1:6,'XTickLabel',{'1','2','3','4','5','J'}, ...
                    'Box','on','FontSize',11,'YGrid','on','GridAlpha',.14);
                if r==2, xlabel(ax,'Target mode or J'); end
                if k==1, ylabel(ax,'Peak mean |w| / h'); end
            end
        end
        a=plot(ax,NaN,NaN,'s','MarkerFaceColor',[.75 .86 .97],'MarkerEdgeColor',colors(1,:));
        b=plot(ax,NaN,NaN,'+','Color',[.15 .17 .2]);
        d=plot(ax,NaN,NaN,'d','MarkerFaceColor',[.95 .23 .14],'Color',[.68 .08 .08]);
        lg=legend(ax,[a b d],{'Fixed-count permutations','Outlier','Designed layout'}, ...
            'Box','off','Orientation','horizontal','FontSize',12);
        lg.Layout.Tile='north';
    case 11
        lay=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
        top=max(.4,1.06*max(vertcat(L.damp{:}),[],'all'));
        styles={'--','-',':'};
        for k=1:4
            ax=nexttile(lay); hold(ax,'on');
            for j=1:3
                plot(ax,P.f,L.damp{k}(:,j),styles{j},'LineWidth',1.55,'Color',colors(j,:));
            end
            ylim(ax,[0 top]); axes_style(ax);
            title(ax,sprintf('(%c)   %d x %d',96+k,k+2,k+2));
            legend(ax,{'0.9 c_i','1.0 c_i','1.1 c_i'},'Box','off','Location','northeast');
        end
end
exportgraphics(fig,fullfile(out,sprintf('fig%02d.png',id)),'Resolution',170,'BackgroundColor','white');
end

function axes_style(ax)
grid(ax,'on'); box(ax,'on'); set(ax,'FontSize',11,'GridAlpha',.12,'XLim',[0 100]);
xlabel(ax,'Frequency (Hz)'); ylabel(ax,'Mean |w| / h');
end

function box_at(ax,x,y,color)
% MATLAB percentile convention, linear interpolation at indices N*p+1/2.
y=sort(y(:)); n=numel(y); pos=max(1,min(n,n*[.25 .50 .75]+.5));
lo=floor(pos); t=pos(:)-lo(:); q=y(lo(:)).*(1-t)+y(ceil(pos(:))).*t;
iqr=q(3)-q(1); mask=(y>=q(1)-1.5*iqr & y<=q(3)+1.5*iqr);
bounds=[min(y(mask)) max(y(mask))];
plot(ax,[x x],bounds,'Color',color,'LineWidth',1);
for b=bounds, plot(ax,x+[-.12 .12],[b b],'Color',color,'LineWidth',1); end
patch(ax,x+[-.27 .27 .27 -.27],q([1 1 3 3]),[.73 .86 .98],'EdgeColor',color,'LineWidth',1.1);
plot(ax,x+[-.27 .27],q([2 2]),'Color',[.03 .16 .32],'LineWidth',1.8);
plot(ax,ones(sum(~mask),1)*x,y(~mask),'+','Color',[.13 .15 .19],'MarkerSize',4);
end

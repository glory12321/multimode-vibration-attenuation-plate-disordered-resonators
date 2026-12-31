function paper_fig02(out)
%PAPER_FIG02 Calculate the reduced oscillators and the infinite chains.
% Appendix B gives m1=27.02 kg, w1=10 rad/s, F0=100 N. Divide dynamic
% stiffness by k1=m1*w1^2, mass by m1 and motion by x0=F0/k1. This yields
% the same dimensionless problem as the original save_excel_all.m script.
if ~isfolder(out), mkdir(out); end
r=(0:.001:4).'; mu=.10;
% (A3) SM tuning
ds=2/(1+mu)*sqrt((2/3)*(16+23*mu+9*mu^2+2*(2+mu)*sqrt(4+3*mu)) ...
    /(64+80*mu+27*mu^2));
zs=.25*sqrt((8+9*mu-4*sqrt(4+3*mu))/(1+mu));
% (A4) Approximate MIM tuning. Only the internal damper is active.
m2=mu/(1+2.51*mu^1.017);
d2=(1+3.95*mu)^.21; d3=d2/(1+2.503*mu^1.015);
z3=.657*(3*mu/(1+2.5*mu))^.524;
[su,lsu]=chain(r,mu,ds,0);
[sd,lsd]=chain(r,mu,ds,zs);
[mu0,lmu]=chain(r,[m2 mu-m2],[d2 d3],[0 0]);
[md,lmd]=chain(r,[m2 mu-m2],[d2 d3],[0 z3]);
bareRaw=1./abs(1-r.^2); bare=bareRaw;
bare(r==1)=NaN;       % plot a true pole as a break in the line
resp=table(r,bare,sd,md,su,mu0,bareRaw,'VariableNames', ...
    {'omega_over_omega1','primary_x1_over_x0','sm_damped_x1_over_x0', ...
     'mim_damped_x1_over_x0','sm_undamped_x1_over_x0', ...
     'mim_undamped_x1_over_x0','primary_x1_over_x0_raw'});
att=table(r,lsu,lmu,lsd,lmd,'VariableNames', ...
    {'omega_over_omega1','sm_undamped_im_kd','mim_undamped_im_kd', ...
     'sm_damped_im_kd','mim_damped_im_kd'});
writetable(resp,fullfile(out,'fig02_response.csv'));
writetable(att,fullfile(out,'fig02_attenuation.csv'));
fprintf('Fig. 2, damped maxima on the 0.001 grid: SM %.7f, MIM %.7f\n',max(sd),max(md));

ink=[.105 .165 .24]; blue=[.025 .36 .69]; red=[.83 .245 .105];
c={blue,red}; raw=[lsu lmu]; damp=[lsd lmd];
fig=figure('Color','w','Visible','off','Units','pixels','Position',[60 40 1070 1100]);
clean=onCleanup(@() close(fig)); %#ok<NASGU>
names={'(a)  Single-mass lattice','Mass-in-mass lattice'};
for j=1:2
    left=.09+.477*(j-1);
    ax=axes(fig,'Position',[left .842 .397 .116]);
    lattice(ax,j,ink,c{j});
    text(ax,15.5,10.18,names{j},'FontSize',13,'FontWeight','bold', ...
        'HorizontalAlignment','center','Color',ink,'Clipping','off');
    ax=frame(fig,[left .65 .397 .183],.5,'Im(kd)');
    plot(ax,r,raw(:,j),'-','Color',[.42 .51 .59],'LineWidth',1.35);
    plot(ax,r,damp(:,j),'--','Color',c{j},'LineWidth',2);
    legend(ax,{'Undamped','Damped'},'Location','northwest','Box','off');
end
ax=frame(fig,[.09 .362 .874 .201],.20,'Im(kd)');
title(ax,'(b)  Attenuation per unit cell','FontSize',13,'Color',ink);
bands(ax,r,lsd>.1,lmd>.1,.20);
plot(ax,r,lsd,'--','Color',blue,'LineWidth',2);
plot(ax,r,lmd,'-','Color',red,'LineWidth',2);
yline(ax,.1,':','Color',ink,'LineWidth',1.4);
legend(ax,{'Damped SM','Damped MIM','Threshold 0.1'},'Location','northwest','Box','off');
ax=frame(fig,[.09 .067 .874 .206],6,'|x_1/x_0|');
title(ax,'(c)  Forced response of the primary mass','FontSize',13,'Color',ink);
bands(ax,r,sd<bareRaw-1e-12,md<bareRaw-1e-12,6);
plot(ax,r,bare,':','Color',ink,'LineWidth',1.7);
plot(ax,r,sd,'--','Color',blue,'LineWidth',2);
plot(ax,r,md,'-','Color',red,'LineWidth',2);
legend(ax,{'Primary only','Damped SM','Damped MIM'},'Location','northwest','Box','off');
ax=axes(fig,'Position',[.111 .125 .285 .069],'XLim',[0 10],'YLim',[0 3.4], ...
    'Visible','off','NextPlot','add');
plot(ax,[.15 .15],[.75 2.45],'Color',ink,'LineWidth',2);
spring(ax,.15,1.65,1.6,.22,ink);
text(ax,.93,2.36,'k_1','HorizontalAlignment','center','Color',ink,'FontSize',10);
mass(ax,1.65,2.95,1.6,1.42,ink,1);
pair(ax,2.95,4.92,1.6,ink,2);
mass(ax,4.92,6.2,1.6,1.42,red,2);
pair(ax,6.2,8.17,1.6,ink,3);
mass(ax,8.17,9.45,1.6,1.42,red,3);
quiver(ax,1.65,2.81,1.3,0,0,'Color',ink,'LineWidth',1.2,'MaxHeadSize',.75);
text(ax,1.4,2.85,'F','Color',ink,'FontSize',10,'HorizontalAlignment','right');
exportgraphics(fig,fullfile(out,'fig02.png'),'Resolution',220,'BackgroundColor','white');
end

function [amp,attenuation]=chain(r,m,delta,zeta)
% Condense the last mass first. q is the force per displacement supplied
% by the entire attachment at the host. For the chain, replace the ground
% spring by 2*(1-cos(kd)); the positive attenuation is |Im(kd)|.
q=zeros(size(r));
for i=numel(m):-1:1
    p=m(i)*(delta(i)^2+2i*zeta(i)*delta(i)*r);
    q=p-p.^2./(p+q-m(i)*r.^2);
end
q(r==0)=0;
amp=1./abs(1+q-r.^2);
attenuation=abs(imag(acos(1-(r.^2-q)/2)));
end

function ax=frame(fig,pos,ymax,ylab)
ax=axes(fig,'Position',pos,'XLim',[0 1.5],'YLim',[0 ymax], ...
    'XTick',0:.25:1.5,'FontName','Arial','FontSize',11, ...
    'Box','on','TickDir','out','NextPlot','add','GridAlpha',.12,'Layer','top');
grid(ax,'on');
xlabel(ax,'Frequency ratio  \omega/\omega_1'); ylabel(ax,ylab);
end

function bands(ax,x,sm,mim,top)
% Show exclusive regions in pale SM blue or MIM orange, overlap in grey.
shade=[.78 .89 1;1 .86 .75;.83 .85 .88];
region=double(sm)+2*double(mim);
edge=[x(1);.5*(x(1:end-1)+x(2:end));x(end)];
for k=1:3
    d=diff([0;region==k;0]); a=find(d==1); b=find(d==-1);
    for i=1:numel(a)
        xx=edge([a(i) b(i) b(i) a(i)]);
        patch(ax,xx(:),[0;0;top;top],shade(k,:),'EdgeColor','none','HandleVisibility','off');
    end
end
end

function lattice(ax,n,ink,col)
% Three hosts with coupling k1. Internal branches use k2,c2 and k3,c3.
set(ax,'XLim',[0 31],'YLim',[0 9],'Visible','off','NextPlot','add');
for j=0:3
    x=10*j;
    spring(ax,x-.5,x+1.5,3.5,.32,ink);
end
cellNames={'j-1','j','j+1'};
for j=1:3
    x=10*(j-1)+1.5;
    bg=.94*[1 1 1]+.06*col;
    rectangle(ax,'Position',[x .45 8 5.95],'FaceColor',bg,'EdgeColor',ink,'LineWidth',1.15);
    text(ax,x+4,7.72,cellNames{j},'HorizontalAlignment','center', ...
        'Color',ink,'FontSize',10);
    text(ax,x+.37,5.46,'m_1','FontSize',9,'Color',ink);
    if n==1
        pair(ax,x,x+4.5,3.04,ink,2);
        mass(ax,x+4.5,x+7.15,3.04,2.64,col,2);
    else
        pair(ax,x,x+2.08,3.04,ink,2);
        mass(ax,x+2.08,x+3.77,3.04,2.64,col,2);
        pair(ax,x+3.77,x+5.85,3.04,ink,3);
        mass(ax,x+5.85,x+7.54,3.04,2.64,col,3);
    end
end
text(ax,10.5,4.72,'k_1','FontSize',9,'Color',ink,'HorizontalAlignment','center');
end

function mass(ax,x1,x2,y,h,col,k)
rectangle(ax,'Position',[x1 y-h/2 x2-x1 h],'FaceColor',col,'EdgeColor',col);
text(ax,(x1+x2)/2,y,sprintf('m_%d',k),'HorizontalAlignment','center', ...
    'FontSize',9,'Color','w','FontWeight','bold');
end

function spring(ax,x1,x2,y,h,col)
t=[0 .15 .24 .37 .5 .63 .76 .85 1];
plot(ax,x1+t*(x2-x1),y+h*[0 0 1 -1 1 -1 1 0 0],'Color',col,'LineWidth',1.05);
end

function pair(ax,x1,x2,y,col,k)
% A zero coefficient denotes an absent damper.
s=(x2-x1); h=min(.8,s*.22);
if ax.YLim(2)>5, h=.75; end
spring(ax,x1,x2,y+h,.45*h,col);
x=[0 .33 NaN .33 .33 .73 NaN .33 .73 NaN .51 .51 NaN .51 1];
v=[0 0 NaN -.53 .53 .53 NaN -.53 -.53 NaN -.38 .38 NaN 0 0];
plot(ax,x1+s*x,y-h+h*v,'Color',col,'LineWidth',1.15);
text(ax,(x1+x2)/2,y+2.24*h,sprintf('k_%d',k),'FontSize',8.5, ...
    'Color',col,'HorizontalAlignment','center');
text(ax,(x1+x2)/2,y-2.18*h,sprintf('c_%d',k),'FontSize',8.5, ...
    'Color',col,'HorizontalAlignment','center');
end

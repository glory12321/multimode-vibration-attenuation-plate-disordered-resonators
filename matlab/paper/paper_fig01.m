function paper_fig01(out)
%PAPER_FIG01 Redraw the conceptual illustration in Figure 1.
% The four schematic peaks illustrate selectivity. They do not represent
% measured amplitudes or the five-mode numerical benchmark in Figure 9.
if ~isfolder(out), mkdir(out); end
ink=[.105 .165 .24]; rim=[.66 .73 .79]; muted=[.31 .39 .46];
pal=[.79 .20 .17; .79 .51 .04; .025 .51 .39; .14 .34 .74];
fig=figure('Color','w','Visible','off','Units','pixels','Position',[60 30 1020 1080]);
clean=onCleanup(@() close(fig)); %#ok<NASGU>
ax=axes(fig,'Units','normalized','Position',[0 0 1 1],'Visible','off', ...
    'NextPlot','add','XLim',[0 1020],'YLim',[0 1080],'DataAspectRatio',[1 1 1]);
plot(ax,[15 1005],[11 1069],'w.','MarkerSize',1);
label(ax,34,1044,'(a)   Frequency-selective attenuation',15,ink,'left',true);
label(ax,984,1044,'Conceptual responses',11,muted,'right',false);
for k=1:4
    x=43+mod(k-1,2)*496; y=855-floor((k-1)/2)*191;
    col=pal(k,:);
    label(ax,x+56,y+134,sprintf('Type %d',k),12,col,'center',true);
    resonator(ax,x+56,y+13,1.22,col,ink);
    peaks(ax,x+161,y+22,268,105,k,pal,ink);
end
plot(ax,[510 510],[640 1010],'Color',rim);
plot(ax,[45 980],[825 825],'Color',rim);
plot(ax,[34 984],[630 630],'Color',rim,'LineWidth',1.1);

label(ax,34,601,'(b)   Mixed resonator types on a regular grid',15,ink,'left',true);
% Oblique projection. The clamp is x=0 and the rear edge is y=b.
o=[115 301]; a=[441 0]; b=[167 215]; thick=[0 -14];
poly(ax,[o+[0 -20];o+b+[0 -20];o+b+[0 41];o+[0 41]],muted,ink);
poly(ax,[o;o+a;o+a+thick;o+thick],[.62 .70 .79],ink);
poly(ax,[o+a;o+a+b;o+a+b+thick;o+a+thick],[.5 .61 .73],ink);
poly(ax,[o;o+a;o+a+b;o+b],[.9 .94 .98],ink);
poly(ax,[o+[-16 -23];o+b+[-16 -23];o+b+[-16 38];o+[-16 38]], ...
    [.67 .73 .77],ink);
poly(ax,[o+[-16 38];o+b+[-16 38];o+b+[0 41];o+[0 41]],rim,ink);
poly(ax,[o+[-16 -23];o+[0 -20];o+[0 41];o+[-16 38]],muted,ink);
% Display rows run from the back of the plate down to the front.
types=[1 4 2;2 1 3;3 1 4];
for row=1:3
    for col=1:3
        p=o+(col/4)*a+((4-row)/4)*b;
        plot(ax,p(1),p(2),'o','MarkerFaceColor',ink,'MarkerEdgeColor',ink,'MarkerSize',3);
        resonator(ax,p(1),p(2),.65,pal(types(row,col),:),ink);
    end
end
dimension(ax,o+[10 -36],o+a+[0 -36],'a',muted);
dimension(ax,o+a+[21 -16],o+a+b+[21 -16],'b',muted);
label(ax,93,449,'Clamp',10,muted,'left',true);
plot(ax,[148 180],[444 431],'Color',muted);
origin=[47 294];
for v=[34 0;18 34;0 53].'
    quiver(ax,origin(1),origin(2),v(1),v(2),0,'Color',ink,'LineWidth',1.2,'MaxHeadSize',.35);
end
label(ax,90,293,'x',11,ink,'center',false);
label(ax,70,336,'y',11,ink,'center',false);
label(ax,47,359,'z',11,ink,'center',false);
label(ax,863,537,'Dissipative MIM unit',12,ink,'center',true);
resonator(ax,853,326,2.08,pal(3,:),ink);
plot(ax,[774 937],[326 326],'Color',ink,'LineWidth',2.3);
label(ax,853,305,'Plate',11,muted,'center',false);
label(ax,853,467.5,'m_{r2}',10,[1 1 1],'center',true);
label(ax,923,483,'m_{r1}',10,ink,'left',false);
plot(ax,[906 919],[487 487],'Color',ink);
label(ax,918,420,'k_{r2}',10,ink,'left',false);
label(ax,793,420,'c_{r2}',10,ink,'right',false);
label(ax,916,349,'k_{r1}',10,ink,'left',false);
label(ax,793,349,'c_{r1}',10,ink,'right',false);
plot(ax,[547 755 755 797],[447 447 481 481],':','Color',pal(3,:),'LineWidth',1.5);
plot(ax,[34 984],[241 241],'Color',rim,'LineWidth',1.1);

label(ax,34,210,'(c)   Simultaneous attenuation of multiple resonances',15,ink,'left',true);
peaks(ax,99,55,304,102,0,pal,ink);
peaks(ax,623,55,304,102,1:4,pal,ink);
label(ax,251,177,'Bare plate',12,ink,'center',true);
label(ax,775,177,'Disordered MIM array',12,ink,'center',true);
quiver(ax,448,103,108,0,0,'LineWidth',2.1,'Color',muted,'MaxHeadSize',.36);
exportgraphics(fig,fullfile(out,'fig01.png'),'Resolution',220,'BackgroundColor','white');
end

function peaks(ax,x,y,w,h,suppressed,pal,ink)
% Smooth illustrative lobes with a common reference height.
plot(ax,[x x x+w],[y+h y y],'Color',ink,'LineWidth',1.3);
u=linspace(-1,1,160);
for t=1:4
    height=.91;
    if any(suppressed==t), height=.135; end
    lobe=(1-u.^2).^2./(1+12*u.^2);
    plot(ax,x+w*((t-.5)+u*.5)/4,y+2+h*height*lobe, ...
        'Color',pal(t,:),'LineWidth',1.8);
end
label(ax,x+w/2,y-20,'Frequency',10,ink,'center',false);
text(ax,x-18,y+h/2,'Amplitude','Rotation',90,'Color',ink, ...
    'HorizontalAlignment','center','FontName','Arial','FontSize',10);
end

function resonator(ax,x,y,s,col,ink)
% Outer mass, inner mass, and parallel spring-damper connections.
box(ax,x-27*s,y+25*s,54*s,60*s,col,1.2);
box(ax,x-22*s,y+30*s,44*s,50*s,[1 1 1],.5);
box(ax,x-15*s,y+56*s,30*s,23*s,col,1);
for low=[0 30]
    t=y+low*s; a=x+9*s; b=x-9*s;
    z=[0 5 7 10 13 16 19 21 25]; if low==30, z(end)=26; end
    plot(ax,a+s*[0 0 -3 3 -3 3 -3 0 0],t+s*z,'Color',ink,'LineWidth',1.15);
    cx=[0 0 NaN -4 -4 4 4 NaN -3 3 NaN 0 0];
    cy=[0 7 NaN 17 7 7 17 NaN 13 13 NaN 13 z(end)];
    plot(ax,b+s*cx,t+s*cy,'Color',ink,'LineWidth',1.1);
end
plot(ax,x+s*[-14 14],y+[0 0],'Color',ink,'LineWidth',1.15);
end

function box(ax,x,y,w,h,fc,lw)
rectangle(ax,'Position',[x y w h],'FaceColor',fc,'EdgeColor',fc,'LineWidth',lw);
end

function poly(ax,p,fc,ec)
patch(ax,p(:,1),p(:,2),fc,'EdgeColor',ec,'LineWidth',1);
end

function dimension(ax,p,q,str,col)
v=q-p; u=v/norm(v); n=[u(2) -u(1)];
plot(ax,[p(1) q(1)],[p(2) q(2)],'Color',col);
for b=[p;q].'
    plot(ax,b(1)+[-6 6]*n(1),b(2)+[-6 6]*n(2),'Color',col);
end
c=.5*(p+q)+n*14;
label(ax,c(1),c(2),str,12,col,'center',false);
end

function label(ax,x,y,str,pt,col,align,bold)
w='normal'; if bold, w='bold'; end
text(ax,x,y,str,'Color',col,'HorizontalAlignment',align, ...
    'FontSize',pt,'FontName','Arial','FontWeight',w);
end

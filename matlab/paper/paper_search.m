function [cfg,report] = paper_search(cfg,P,out,mode)
%PAPER_SEARCH Deterministic PSO for eight tunings and four assignments.
% No archived matrices, optima, or response data are used. P is the
% freshly assembled modal plate. See docs/search.md for the search policy.
mode=validatestring(mode,{'full','quick'});
settings=[40 120 1e-6;50 200 1e-6;60 200 1e-4];
keep=30;
if strcmp(mode,'quick')
    settings(:,1:2)=repmat([8 4],3,1);
    keep=4;
end
old=rng; cleanup=onCleanup(@() rng(old)); %#ok<NASGU>
bands=[0 15;15 30;30 60;60 100];
lo={[.7 0],[.5 .8 .8 .1]}; hi={[1.3 2],[.95 1.2 1.2 .5]};
labels=["SM","MIM","Layout"];
mass=cfg.mu*cfg.rho*cfg.a*cfg.b*cfg.h;
cfg.sm=zeros(4,2); cfg.mim=zeros(4,4); cfg.layouts=cell(1,4);
tuning=cell(8,1); layout=cell(4,1); traces=cell(12,1); ranks=traces;
fprintf('PSO (%s). Scores use the order-100 power mean.\n',mode);
for j=1:4
    ix=find(P.f>=bands(j,1) & P.f<=bands(j,2));
    % All tunings in this case use the same 6x6 array and modal band.
    C=green(P,6,ix,true,cfg.h);
    A=subgrid(C,1:6:numel(ix));
    for k=1:2
        row=2*(j-1)+k; seed=cfg.seed+100*k+j;
        objective=@(x,limit) uniform(A,x,P.f0(j),mass/36);
        t=tic;
        [X,coarse,his]=swarm(objective,lo{k},hi{k},settings(k,:),keep,seed,false);
        tCoarse=toc(t); t=tic;
        fine=uniform(C,X,P.f0(j),mass/36);
        [best,winner]=min(fine);
        assert(isfinite(best),'No valid tuning on the fine grid.');
        tFine=toc(t);
        x=X(winner,:);
        if k==1
            cfg.sm(j,:)=x;
            parameters=[1 x(1) NaN x(2)];
        else
            cfg.mim(j,:)=x;
            parameters=x;
        end
        meta=summary_row(labels(k),j,seed,settings(k,:),his,winner,coarse,best,tCoarse,tFine);
        tuning{row}=[meta,array2table(parameters,'VariableNames', ...
            {'outer_mass_fraction','delta_outer','delta_inner','zeta_active'})];
        [traces{row},ranks{row}]=record(labels(k),j,seed,his,X,coarse,fine);
    end
end
report.tuning=vertcat(tuning{:});
writetable(report.tuning,fullfile(out,'search_tuning.csv'));
clear C A objective
for n=3:6
    row=8+n-2; seed=cfg.seed+300+n;
    nsites=n*n;
    ix=1:6:numel(P.f);
    C=green(P,n,ix,false,cfg.h);
    C.Z=impedance(C.w,cfg.mim,P.f0(1:4),mass/nsites).';
    objective=@(x,limit) mixed(C,x,limit);
    t=tic;
    [X,coarse,his]=swarm(objective,ones(1,nsites),4*ones(1,nsites), ...
        settings(3,:),keep,seed,true);
    tCoarse=toc(t); t=tic;
    clear objective C
    D=green(P,n,1:numel(P.f),false,cfg.h);
    D.Z=impedance(D.w,cfg.mim,P.f0(1:4),mass/nsites).';
    fine=mixed(D,X,inf(size(X,1),1));
    [best,winner]=min(fine);
    assert(isfinite(best),'No valid layout on the fine grid.');
    tFine=toc(t);
    clear D
    % paper_sites enumerates left to right from the top row down.
    cfg.layouts{n-2}=reshape(X(winner,:),n,n).';
    meta=summary_row(labels(3),n,seed,settings(3,:),his,winner,coarse,best,tCoarse,tFine);
    meta.layout_rowwise="L"+join(string(X(winner,:)),"",2);
    layout{n-2}=meta;
    [traces{row},ranks{row}]=record(labels(3),n,seed,his,X,coarse,fine);
end
report.layouts=vertcat(layout{:});
report.trace=vertcat(traces{:});
report.candidates=vertcat(ranks{:});
report.mode=mode;
writetable(report.layouts,fullfile(out,'search_layouts.csv'));
writetable(report.trace,fullfile(out,'search_trace.csv'));
writetable(report.candidates,fullfile(out,'search_candidates.csv'));
end

function C=green(P,n,ix,identical,h)
% At each frequency G maps reactions to mounting displacements and
% H maps the same point forces to all 101 transverse edge samples.
R=paper_sites(P,n,1); ns=n^2; nf=numel(ix);
C.w=2*pi*reshape(P.f(ix),[],1); C.h=h;
C.e=reshape(P.edge0(:,ix),size(P.edge,1),1,nf);
C.H=zeros(size(P.edge,1),ns,nf);
u=R*P.free(:,ix);
if identical
    C.d=zeros(ns,1,nf);
else
    C.G=zeros(ns,ns,nf); C.u=u;
end
for k=1:nf
    V=P.invD(:,ix(k)).*R.';
    G=R*V; H=P.edge*V;
    if identical
        % Identical impedances commute with the site eigenvectors.
        [Q,d]=eig(.5*(G+G.'),'vector');
        C.d(:,1,k)=d;
        C.H(:,:,k)=(H*Q).*(u(:,k).'*Q);
    else
        C.G(:,:,k)=G;
        C.H(:,:,k)=H;
    end
end
if ~identical
    [~,order]=sort(min(abs(P.f(ix(:))-reshape(P.f0(1:5),1,[])),[],2));
    C.order=order(:).';
end
end

function A=subgrid(C,ix)
A.w=C.w(ix); A.h=C.h; A.e=C.e(:,:,ix);
A.H=C.H(:,:,ix); A.d=C.d(:,:,ix);
end

function Z=impedance(w,x,ref,mass)
% Each column is one SM or MIM design. Eliminate the resonator masses.
omega=2*pi*reshape(ref,1,[]);
if size(x,2)==2
    r=omega.*x(:,1).';
    p=r.^2+2i*w.*(r.*x(:,2).');
    Z=-mass*w.^2.*p./(p-w.^2);
else
    a=x(:,1).'; b=1-a;
    k=a.*(omega.*x(:,2).').^2;
    v=omega.*x(:,3).';
    q=b.*v.^2+2i*w.*(b.*v.*x(:,4).');
    Z=-mass*w.^2.*k.*(q-a.*b.*w.^2)./((k-a.*w.^2).*(q-b.*w.^2)-q.*b.*w.^2);
end
end

function score=uniform(C,x,ref,mass)
% Many trial impedances, one eigendecomposition per frequency.
z=impedance(C.w,x,ref,mass);
nb=size(x,1); nf=numel(C.w);
A=zeros(nb,nf);
for first=1:96:nf
    id=first:min(first+95,nf);
    zz=reshape(z(id,:).',1,nb,[]);
    coeff=zz./(1+C.d(:,:,id).*zz);
    edge=C.e(:,:,id)-pagemtimes(C.H(:,:,id),coeff);
    A(:,id)=reshape(mean(abs(edge),1),nb,[])/C.h;
end
score=power100(A);
end

function score=mixed(C,x,limit)
% Different sites have different impedance. Batch the solves over
% frequencies and particles while keeping the working set bounded.
ns=size(x,2); nf=numel(C.w); nb=size(x,1);
idx=(1:nb).'; A=zeros(nb,nf); I=eye(ns);
offset=0; chunk=8;
while offset<nf && ~isempty(idx)
    last=min(nf,offset+chunk); id=C.order(offset+1:last);
    nt=numel(idx); ny=numel(id);
    types=x(idx,:).';
    z=reshape(C.Z(types(:),id),ns,1,nt,ny);
    M=I+reshape(C.G(:,:,id),ns,ns,1,ny).*z;
    rhs=reshape(C.u(:,id),ns,1,1,ny).*z;
    q=reshape(pagemldivide(M,rhs),ns,nt,ny);
    e=C.e(:,:,id)-pagemtimes(C.H(:,:,id),q);
    a=reshape(mean(abs(e),1),nt,ny)/C.h;
    A(idx,id)=a;
    % A single amplitude divided by nf^(1/100) bounds the final score
    % from below. Stop only if both personal best and shortlist are lost.
    drop=max(a,[],2)>limit(idx)*nf^.01*(1+1e-12);
    A(idx(drop),1)=Inf;
    idx=idx(~drop);
    offset=last; chunk=32;
end
score=power100(A);
end

function v=power100(A)
scale=max(A,[],2);
v=scale.*mean((A./max(scale,realmin)).^100,2).^.01;
v(~isfinite(v))=Inf;
end

function [pool,F,history]=swarm(objective,lo,hi,opts,keep,seed,discrete)
% Normalized global-best PSO. The coarse shortlist contains distinct
% candidates from every generation and is rescored on the full grid.
rng(seed,'twister');
ns=opts(1); maxit=opts(2); tol=opts(3); dim=numel(lo);
x=rand(ns,dim); v=.2*(rand(ns,dim)-.5);
pbest=x; fp=inf(ns,1); history=zeros(maxit+1,1);
pool=zeros(0,dim); F=zeros(0,1);
for it=0:maxit
    trial=lo+(hi-lo).*x;
    if discrete, trial=round(trial); end
    [u,~,group]=unique(trial,'rows');
    [known,where]=ismember(u,pool,'rows');
    val=inf(size(u,1),1);
    val(known)=F(where(known));
    if any(~known)
        limit=accumarray(group,fp,[],@max);
        if numel(F)<keep
            limit(:)=Inf;
        else
            limit=max(limit,F(end));
        end
        val(~known)=objective(u(~known,:),limit(~known));
    end
    add=~known & isfinite(val);
    pool=[pool;u(add,:)]; %#ok<AGROW>
    [F,ord]=sort([F;val(add)]);
    len=min(numel(F),keep);
    assert(len>0,'All particle scores are invalid.');
    F=F(1:len); pool=pool(ord(1:len),:);
    trialScore=val(group);
    better=trialScore<fp;
    fp(better)=trialScore(better); pbest(better,:)=x(better,:);
    [history(it+1),ibest]=min(fp);
    if it>=20 && history(it-19)-history(it+1)<=tol*max(history(it-19),eps)
        break
    end
    if it==maxit, break; end
    inertia=.86-.46*it/maxit;
    v=inertia*v+1.6*rand(ns,dim).*(pbest-x)+1.6*rand(ns,dim).*(pbest(ibest,:)-x);
    v=min(max(v,-.35),.35);
    x=x+v;
    wall=(x>1 | x<0);
    x(wall)=1-abs(1-abs(x(wall)));
    v(wall)=-.5*v(wall);
end
history=history(1:it+1);
end

function t=summary_row(model,id,seed,opts,his,win,c,f,t1,t2)
t=table(model,id,seed,opts(1),numel(his)-1,opts(2),opts(3),win,c(win),f,t1,t2, ...
    'VariableNames',{'model','case_or_side','seed','swarm_size','iterations', ...
    'max_iterations','tolerance','selected_coarse_rank','coarse_p100', ...
    'fine_p100','coarse_seconds','fine_seconds'});
fprintf('PSO %s %d, %d updates. Fine p100 %.8g (%.2fs coarse + %.2fs fine)\n', ...
    char(model),id,numel(his)-1,f,t1,t2);
end

function [trace,ranked]=record(model,id,seed,his,x,c,f)
n=numel(his);
trace=table(repmat(model,n,1),repmat(id,n,1),repmat(seed,n,1),(0:n-1).',his, ...
    'VariableNames',{'model','case_or_side','seed','iteration','best_coarse_p100'});
n=numel(f); [~,order]=sort(f); rank=zeros(n,1); rank(order)=(1:n).';
if model=="Layout"
    param="L"+join(string(x),"",2);
else
    param=join(compose("%.17g",x)," ",2);
end
ranked=table(repmat(model,n,1),repmat(id,n,1),repmat(seed,n,1),(1:n).',c,rank,f,param, ...
    'VariableNames',{'model','case_or_side','seed','coarse_rank','coarse_p100', ...
    'fine_rank','fine_p100','parameters_or_layout'});
end

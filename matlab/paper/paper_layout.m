function L=paper_layout(P,c,out,doRandom,doDamping)
%PAPER_LAYOUT Compute Fig. 9 and Table 5 and optional perturbation tests.
% All design matrices use large y in the first row and advance x first.
Z=paper_impedance(c,P);
if doDamping, Z=[Z paper_impedance(c,P,.9) paper_impedance(c,P,1.1)]; end
L.Y=zeros(numel(P.f),4); L.peaks=zeros(4,5); L.damp=cell(4,1);
L.samples=cell(4,1); L.summary=zeros(4,6);
sites=[]; responses=[]; damping=[];
if doRandom, random=cell(4,1); end
for k=1:4
    n=k+2; grid=c.layouts{k};
    assert(isequal(size(grid),[n n]) && all(ismember(grid,1:4),'all'));
    [R,x,y]=paper_sites(P,n,1);
    base=reshape(grid.',[],1); types=base;
    sites=[sites;repmat(n,n^2,1),repelem((1:n).',n),repmat((1:n).',n,1),x,y,base]; %#ok<AGROW>
    if doDamping, types=[types base+4 base+8]; end
    if doRandom
        perm=assignments(grid,c.samples,c.seed+n);
        fprintf('Grid %d x %d: %d unique fixed-composition permutations.\n',n,n,size(perm,2));
        first=size(types,2)+1;
        types=[types perm]; %#ok<AGROW>
    end
    Y=paper_response(P,R,Z*(c.mu*P.mass/n^2),types);
    pk=zeros(size(types,2),5);
    for m=1:5, pk(:,m)=max(Y(P.windows(:,m),:),[],1).'; end
    L.Y(:,k)=Y(:,1); L.peaks(k,:)=pk(1,:);
    responses=[responses;[repmat(n,numel(P.f),1) P.f P.bare Y(:,1)]]; %#ok<AGROW>
    if doDamping
        L.damp{k}=Y(:,[2 1 3]);
        damping=[damping;[repmat(n,numel(P.f),1) P.f L.damp{k}]]; %#ok<AGROW>
    end
    if doRandom
        N=size(perm,2);
        group=pk(first:end,:); score=max(group,[],2);
        L.samples{k}=[group score];
        J=max(pk(1,:)); med=median(score);
        L.summary(k,:)=[n N c.seed+n J med 100*(1-J/med)];
        T=array2table([n*ones(N,1) (1:N).' group score max(Y(:,first:end),[],1).'], ...
            'VariableNames',{'na','Random_ID','Mode1','Mode2','Mode3','Mode4','Mode5','Maximum_Mode1_5','Global_Maximum'});
        T.layout_rowwise="L"+string(char(perm.'+48));
        random{k}=T;
    end
end
writetable(array2table(sites,'VariableNames',{'na','row_from_top','col_from_left','x_over_a','y_over_b','type'}),fullfile(out,'layouts.csv'));
writetable(array2table(responses,'VariableNames',{'na','frequency_hz','bare_over_h','damped_over_h'}),fullfile(out,'responses.csv'));
if doDamping
    writetable(array2table(damping,'VariableNames',{'na','frequency_hz','zeta_090','zeta_100','zeta_110'}),fullfile(out,'damping.csv'));
end
if doRandom
    writetable(vertcat(random{:}),fullfile(out,'random_peaks.csv'));
    T=array2table(L.summary,'VariableNames',{'na','N','seed','J_opt','J_median','reduction_percent'});
    writetable(T,fullfile(out,'random_summary.csv')); disp(T);
end
end

function V=assignments(grid,N,seed)
% Same permutation stream as the original study. No codes or scores are loaded.
% Sample the column-major vector, then export and solve in row-major order.
v=grid(:); counts=accumarray(v,1,[4 1]);
nPossible=round(exp(gammaln(numel(v)+1)-sum(gammaln(counts+1))));
N=min(N,nPossible-1);
if N==0
   error('The optimized grid contains only one type. A permutation study has no distinct controls.');
end
rng(seed,'twister'); seen=containers.Map('KeyType','char','ValueType','logical');
seen(char(v.'+48))=true;
V=zeros(numel(v),N); i=0; tries=0;
while i<N
    tries=tries+1; assert(tries<max(10000,200*N),'Unable to obtain enough unique assignments.');
    u=v(randperm(numel(v))); key=char(u.'+48);
    if ~isKey(seen,key)
        seen(key)=true; i=i+1;
        V(:,i)=reshape(reshape(u,size(grid)).',[],1);
    end
end
end

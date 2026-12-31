function A=paper_modes(P,c,out,ids)
%PAPER_MODES Tables 1 and 2, in Hz. Both columns are freshly calculated.
A=cell(1,2);
if ismember(2,ids)
    [fb,fc]=paper_fem(c,P.f0(1),c.femN);
    n=P.n;
    [~,x,y]=paper_sites(P,2,1);
    B=zeros(4,5*n); B(:,2*n+(1:n))=paper_basis(x,y,c.order);
    I=eye(4); O=zeros(4); t=c.mim(1,:);
    m=c.mu*P.mass/4; mo=m*t(1); mi=m-mo;
    ko=mo*(2*pi*P.f0(1)*t(2))^2; ki=mi*(2*pi*P.f0(1)*t(3))^2;
    G=[B -I O]; L=[zeros(4,5*n) I -I];
    Mc=blkdiag(P.M,mo*I,mi*I);
    Kc=blkdiag(P.K,zeros(8))+ko*(G.'*G)+ki*(L.'*L);
    fcTheory=sort(1./sqrt(eig(Mc,Kc,'chol'))/(2*pi));
    A{2}=[(1:13).' fcTheory(1:13) fc];
else
    fb=paper_fem(c,P.f0(1),c.femN);
end
if ismember(1,ids), A{1}=[(1:5).' P.f0 fb]; end
for i=ids(:).'
    assert(all(isfinite(A{i}),'all') && all(A{i}(:,2:3)>0,'all'));
    T=array2table(A{i},'VariableNames',{'Mode','Theory_Hz','MATLAB_MITC4_Hz'});
    writetable(T,fullfile(out,sprintf('table%02d.csv',i)));
    fprintf('Table %d. Independent square MITC4 mesh with %d elements per side.\n',i,c.femN);
    disp(T);
end
end

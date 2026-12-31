function Y=paper_response(P,R,Z,types)
%PAPER_RESPONSE Exact condensation at sites, for several assignments at once.
% types(i,j) selects the column of Z for site i, assignment j.
% With u = u0 - G*r and r = diag(z)*u, solve (I + diag(z)*G)*r = diag(z)*u0.
n=size(R,1); nt=size(types,2); I=eye(n);
assert(size(types,1)==n && size(Z,1)==numel(P.f));
Y=zeros(numel(P.f),nt);
for j=1:numel(P.f)
    G=P.invD(:,j).*R.';
    z=reshape(Z(j,types(:)),n,1,nt);
    reaction=pagemldivide(I+z.*(R*G),z.*(R*P.free(:,j)));
    edge=P.edge0(:,j)-(P.edge*G)*reshape(reaction,n,nt);
    Y(j,:)=mean(abs(edge),1)/P.h;
end
assert(all(isfinite(Y),'all'),'Nonfinite forced response.');
end

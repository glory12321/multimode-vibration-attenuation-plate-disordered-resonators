function [M,K]=paper_assemble(c)
%PAPER_ASSEMBLE First-order shear deformation plate with five fields.
% Separated Gauss integration of products and derivatives on the unit square.
% Order of coefficients matches paper_basis. The 2 edge polynomials are
% dimensionless here. Coordinate and integration measures carry a and b.
m=c.order; q=m+1; nq=c.nq;
assert(nq>=max(24,4*m),'Increase the quadrature order.');
j=1:nq-1; u=j./sqrt(4*j.^2-1);
[V,D]=eig(diag(u,1)+diag(u,-1));
x=(diag(D)+1)/2; w=V(1,:).'.^2;
k=pi*(0:m);
X=[cos(x*k),x.*(x-1).^2,x.^2.*(x-1)];
dX=[-sin(x*k).*k,(x-1).*(3*x-1),x.*(3*x-2)];
x0=[ones(1,q),0,0];
i=[repelem(1:q,q),1:q,1:q,repelem(q+(1:2),q)];
j=[repmat(1:q,1,q),repelem(q+(1:2),q),1:q,1:q];
A=X'*(w.*X); B=dX'*(w.*X); C=dX'*(w.*dX);
G=c.a*c.b*(A(i,i).*A(j,j));
Gxx=(c.b/c.a)*(C(i,i).*A(j,j)); Gyy=(c.a/c.b)*(A(i,i).*C(j,j));
Gx=c.b*(B(i,i).*A(j,j)); Gy=c.a*(A(i,i).*B(j,j));
Gxy=B(i,i).*B(j,j).';
penalty=c.penalty*c.b*(x0(i).'*x0(i)).*A(j,j);
A11=c.E*c.h/(1-c.nu^2); A12=c.nu*A11; A66=c.E*c.h/(2*(1+c.nu));
s=c.ks*A66; r=c.h^2/12;
T=A11*Gxx+A66*Gyy; S=A11*Gyy+A66*Gxx;
F=A12*Gxy+A66*Gxy.'; Z=zeros(size(G));
M=c.rho*c.h*blkdiag(G,G,G,r*G,r*G);
K=[T+penalty,F,Z,Z,Z;
   F.',S+penalty,Z,Z,Z;
   Z,Z,s*(Gxx+Gyy)+penalty,s*Gx,s*Gy;
   Z,Z,s*Gx.',s*G+r*T+penalty,r*F;
   Z,Z,s*Gy.',r*F.',s*G+r*S+penalty];
M=(M+M.')/2; K=(K+K.')/2;
end

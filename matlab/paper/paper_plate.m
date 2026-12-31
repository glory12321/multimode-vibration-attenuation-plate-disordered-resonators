function P=paper_plate(c)
%PAPER_PLATE Assemble from scalar inputs, with no saved modes or matrices.
[P.M,P.K]=paper_assemble(c);
P.order=c.order; P.f=c.f(:); n=size(P.M,1)/5; P.n=n;
P.mass=c.a*c.b*c.h*c.rho;
% A homogeneous symmetric plate under transverse forcing has no in-plane response.
% Retain all 3n bending/shear coordinates. The reciprocal problem resolves low
% eigenvalues of this system better in double precision.
ix=2*n+1:5*n;
assert(~nnz(P.K(1:2*n,ix)) && ~nnz(P.M(1:2*n,ix)));
[U,D]=eig(P.M(ix,ix),P.K(ix,ix),'chol');
U=U./sqrt(sum(U.*(P.M(ix,ix)*U),1));
P.W=U(1:n,:);
lambda=1./diag(D);
assert(all(lambda>0),'Unstable or singular plate matrices.');
f0=sort(sqrt(lambda)/(2*pi)); P.f0=f0(1:5);
force=c.force*(paper_basis(c.loadXY(1),c.loadXY(2),c.order)*P.W).';
P.edge=paper_basis(ones(c.nEdge,1),linspace(0,1,c.nEdge).',c.order)*P.W;
P.invD=1./(lambda-(2*pi*P.f.').^2);
P.free=P.invD.*force; P.edge0=P.edge*P.free;
P.bare=mean(abs(P.edge0),1).'/c.h; P.h=c.h;
P.windows=abs(P.f-P.f0.')<=c.halfWindow;
assert(all(any(P.windows,1)),'Frequency band does not cover five windows.');
assert(all(isfinite(P.bare)),'The grid hits an undamped pole. Shift the grid.');
end

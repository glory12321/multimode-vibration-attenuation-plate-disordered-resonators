function [fb,fc] = paper_fem(cfg,refHz,n)
%PAPER_FEM Independent rectangular MITC4 model of the cantilever, Tables 1-2.
%   [fb,fc] = paper_fem(cfg,refHz,36) gives frequencies in Hz. The four
%   type-1 undamped resonators are tuned to the same external reference
%   frequency as the analytical calculation. n must be divisible by three.
%   This is a MATLAB cross-check, independent of the journal's COMSOL run.
if nargin<3 || isempty(n), n=36; end
validateattributes(n,{'numeric'},{'real','scalar','integer','>=',3});
assert(mod(n,3)==0,'Use a multiple of 3 to put all attachments on nodes.');
validateattributes(refHz,{'numeric'},{'real','scalar','finite','positive'});
hx=cfg.a/n; hy=cfg.b/n;
[ke,me]=rectangle(cfg,hx,hy);
% Node numbers increase first along y. Element order is counterclockwise
% starting at the lower left. Each node carries w, phi_x, phi_y in order.
nodes=reshape(1:(n+1)^2,n+1,n+1);
ll=nodes(1:n,1:n); ll=ll(:).';
corners=[ll;ll+n+1;ll+n+2;ll+1];
edofs=reshape(3*corners(:).'+(-2:0).',12,[]);
nd=3*numel(nodes);
[ii,jj]=ndgrid(1:12);
rows=edofs(ii(:),:); cols=edofs(jj(:),:);
K=sparse(rows(:),cols(:),repmat(ke(:),n*n,1),nd,nd);
M=sparse(rows(:),cols(:),repmat(me(:),n*n,1),nd,nd);
% Consistent line integral of the three support springs at x=0.
lineMass=spdiags([ones(n+1,1) [2;4*ones(n-1,1);2] ones(n+1,1)],-1:1,n+1,n+1);
id=1:3*(n+1);
K(id,id)=K(id,id)+cfg.penalty*hy/6*kron(lineMass,speye(3));
K=(K+K.')/2; M=(M+M.')/2;
fb=lowest(K,M,5);
if nargout<2, return; end
% Undamped stiffness contributions come from (w-u_outer) and
% (u_outer-u_inner). No offset, rigid patch or extra attached inertia.
idx=1+[n/3 2*n/3];
site=nodes(idx,idx);
B=sparse((1:4).',3*site(:)-2,ones(4,1),4,nd);
I=speye(4); Z=sparse(4,4);
A=[B -I Z]; C=[sparse(4,nd) I -I];
t=cfg.mim(1,:);
m=cfg.mu*cfg.rho*cfg.a*cfg.b*cfg.h/4;
mo=m*t(1); mi=m-mo;
ko=mo*(2*pi*refHz*t(2))^2;
ki=mi*(2*pi*refHz*t(3))^2;
K=blkdiag(K,sparse(8,8))+ko*(A.'*A)+ki*(C.'*C);
M=blkdiag(M,mo*I,mi*I);
fc=lowest(K,M,13);
end

function [K,M]=rectangle(c,hx,hy)
% Four-node Reissner-Mindlin element. Bilinear isoparametric shape
% functions on [-1,1]^2 with a constant diagonal Jacobian.
cx=[-1 1 1 -1]; cy=[-1 -1 1 1];
w=1:3:12; u=w+1; v=w+2;
D=c.E*c.h^3/(12*(1-c.nu^2))*[1 c.nu 0;c.nu 1 0;0 0 (1-c.nu)/2];
S=c.ks*c.E*c.h/(2*(1+c.nu));
J=c.rho*c.h*diag([1 c.h^2/12 c.h^2/12]);
K=zeros(12); M=K;
for xi=[-1 1]/sqrt(3)
    for eta=[-1 1]/sqrt(3)
        N=(1+cx*xi).*(1+cy*eta)/4;
        dx=cx.*(1+cy*eta)/(2*hx);
        dy=cy.*(1+cx*xi)/(2*hy);
        L=kron(N,eye(3));
        B=zeros(3,12); B(1,u)=dx; B(2,v)=dy; B(3,u)=dy; B(3,v)=dx;
        % Interpolate gamma_xz between the bottom and top edge midpoints
        % and gamma_yz between the left and right edge midpoints (MITC4).
        T=zeros(2,12);
        T(1,w)=dx; T(1,u)=(1+cy*eta)/4;
        T(2,w)=dy; T(2,v)=(1+cx*xi)/4;
        K=K+(B.'*D*B+S*(T.'*T))*hx*hy/4;
        M=M+L.'*J*L*hx*hy/4;
    end
end
end

function f=lowest(K,M,n)
% A fixed start vector keeps the user's random stream untouched.
j=(1:size(K,1)).';
v=sin(sqrt(2)*j)+cos(sqrt(5)*j);
[~,L,flag]=eigs(K,M,n,0,'StartVector',v/norm(v), ...
    'SubspaceDimension',min(size(K,1),max(36,3*n)), ...
    'Tolerance',1e-10,'MaxIterations',600);
z=diag(L);
assert(flag==0 && isreal(z) && all(isfinite(z) & z>0), ...
    'The finite element eigensolve did not return positive converged modes.');
f=sort(sqrt(z))/(2*pi);
end

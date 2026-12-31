function [H,Hx,Hy]=paper_basis(x,y,m)
%PAPER_BASIS Normalized coordinates, derivatives with respect to x/a and y/b.
x=x(:); y=y(:); q=m+1;
assert(numel(x)==numel(y));
[U,dU]=oneline(x,m); [V,dV]=oneline(y,m);
i=[repelem(1:q,q),1:q,1:q,repelem(q+(1:2),q)];
j=[repmat(1:q,1,q),repelem(q+(1:2),q),1:q,1:q];
H=U(:,i).*V(:,j);
if nargout>1, Hx=dU(:,i).*V(:,j); Hy=U(:,i).*dV(:,j); end
end

function [X,dX]=oneline(x,m)
k=pi*(0:m);
X=[cos(x*k),x.*(x-1).^2,x.^2.*(x-1)];
dX=[-sin(x*k).*k,(x-1).*(3*x-1),x.*(3*x-2)];
end

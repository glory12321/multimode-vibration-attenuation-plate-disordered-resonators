function [R,x,y]=paper_sites(P,n,scale)
%PAPER_SITES Ordered from upper left to lower right, normalized x/a, y/b.
s=.5+((1:n)-(n+1)/2)*scale/(n+1);
x=repmat(s(:),n,1); y=repelem(flipud(s(:)),n);
R=paper_basis(x,y,P.order)*P.W;
end

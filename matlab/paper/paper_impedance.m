function [Z,S]=paper_impedance(c,P,factor)
%PAPER_IMPEDANCE Point dynamic stiffness per unit resonator mass.
if nargin<3, factor=1; end
w=2*pi*P.f; ref=2*pi*P.f0(1:4).';
mo=c.mim(:,1).'; mi=1-mo;
ko=mo.*(ref.*c.mim(:,2).').^2;
ki=mi.*(ref.*c.mim(:,3).').^2;
ci=factor*2*c.mim(:,4).'.*sqrt(mi.*ki);
q=ki+1i*w.*ci;
Z=ko-ko.^2./(ko-w.^2.*mo+q-q.^2./(q-w.^2.*mi));
ks=(ref.*c.sm(:,1).').^2;
p=ks+1i*w.*(2*sqrt(ks).*c.sm(:,2).');
S=p-p.^2./(p-w.^2);
end

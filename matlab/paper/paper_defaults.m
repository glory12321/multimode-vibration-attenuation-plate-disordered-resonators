function c=paper_defaults()
%PAPER_DEFAULTS Physical inputs and experimental design, all quantities SI.
% Coordinates for the point force and layouts are fractions of the side lengths.
c.a=1; c.b=1; c.h=.01; c.E=70e9; c.nu=.33; c.rho=2702; c.ks=5/6;
c.penalty=1e9; c.order=8; c.nq=48; c.femN=36;
c.force=100; c.loadXY=[.25 .25]; c.nEdge=101;
c.f=(0:.05:100).'; c.halfWindow=2;
c.mu=.10; c.massLevels=(2:2:10)/100; c.spacing=(1:5)/5;
c.seed=20260825; c.samples=500;
% Appendix C. SM columns: frequency ratio, damping ratio.
% MIM columns: outer mass fraction, outer and inner frequency ratios, inner damping.
c.sm=[.9234 .1659; .9396 .1513; .9193 .1635; 1.0402 .1609];
c.mim=[.8336 1.0619 .8852 .2834; .8646 1.0492 .9091 .2575; ...
       .8262 1.0510 .8606 .3122; .8754 1.1361 .9990 .2156];
% Input designs of Fig. 9. The first row is nearest y=b, x increases rightward.
% The optional PSO route replaces the parameters and these four grids.
c.layouts={ [1 2 1;1 3 1;4 2 1], ...
    [4 2 1 1;1 1 1 1;1 3 1 1;4 4 2 1], ...
    [1 1 1 1 1;4 3 1 1 1;3 3 1 1 1;1 1 1 1 1;1 4 2 2 1], ...
    [1 2 4 2 1 1;4 2 1 3 1 1;1 1 4 1 1 1;1 3 1 1 1 1;1 3 1 1 1 1;1 1 2 2 1 1] };
end

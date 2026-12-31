function out=validate_reproduction(out)
%VALIDATE_REPRODUCTION Check a complete run without any external data.
%   validate_reproduction()       % build and test the published cases
%   validate_reproduction(out)    % test a fresh complete result directory
% These are internal checks, not a comparison with historical reference files.
if nargin==0, out=run_published_cases(); end
meta=jsondecode(fileread(fullfile(out,'run.json')));
assert(strcmp(meta.target,'all'),'Pass the directory from a complete run.');
f=meta.config.f(:); f0=meta.plateFrequenciesHz(:); N=numel(f);
read=@(s) readmatrix(fullfile(out,[s '.csv']),'NumHeaderLines',1);
names=[compose('fig%02d',1:11),compose('table%02d',1:5)];
for k=1:16
    info=imfinfo(fullfile(out,[names{k} '.png']));
    assert(info.Width>300 && info.Height>150,'Image incomplete: %s',names{k});
end
B=read('table01'); C=read('table02');
assert(isequal(size(B),[5 3]) && isequal(size(C),[13 3]));
assert(all(isfinite([B;C]),'all') && all([B;C]>0,'all'));
assert(all(diff(B)>0,'all') && all(diff(C)>0,'all'));
near(B(:,2),f0,'Table 1');
A=read('fig02_response'); D=read('fig02_attenuation');
assert(size(A,1)==4001 && size(D,1)==4001 && all(isfinite(D),'all'));
near(A(:,1),D(:,1),'Fig. 2 grid');
assert(isnan(A(A(:,1)==1,2)) && isinf(A(A(:,1)==1,7)));
near(A(1,2:7),ones(1,6),'Fig. 2 static response');
for id=[4 6]
    points=read(sprintf('fig%02d_coordinates',id));
    assert(size(points,1)==90*(id==4)+180*(id==6));
    xy=(points(:,3:4)-.5).*(points(:,1)+1)./points(:,2)+(points(:,1)+1)/2;
    near(xy,round(xy),'Mounting coordinates');
end
data=read('responses'); damp=read('damping'); layouts=read('layouts');
stats=read('random_summary'); T=read('table05'); count=read('table03');
random=readtable(fullfile(out,'random_peaks.csv'),'TextType','string');
assert(size(data,1)==4*N && height(random)==sum(stats(:,2)));
near(data(:,[1 2 4]),damp(:,[1 2 4]),'Figs. 9 and 11 nominal response');
if meta.searchExecuted
    W=readtable(fullfile(out,'search_tuning.csv'));
    L=readtable(fullfile(out,'search_layouts.csv'),'TextType','string');
    assert(height(W)==8 && height(L)==4);
end
bands=[0 15;15 30;30 60;60 100];
win=abs(f-f0.')<=meta.config.halfWindow;
for k=1:4
    n=k+2;
    Y=data(data(:,1)==n,:); R=read(sprintf('fig03_case%d',k));
    near(Y(:,2:3),R(:,1:2),'Bare response');
    near(R(:,1),f,'Frequency vector');
    assert(all(isfinite([Y R]),'all'));
    pk=zeros(1,5);
    for j=1:5, pk(j)=max(Y(win(:,j),4)); end
    near(T(k,:),[n pk],'Table 5');
    Q=random(random.na==n,:);
    ids=char(Q.layout_rowwise); ids=double(ids(:,2:end))-48;
    base=layouts(layouts(:,1)==n,6).';
    assert(numel(base)==n^2 && size(unique(ids,'rows'),1)==height(Q));
    assert(~ismember(base,ids,'rows') && all(sort(ids,2)==sort(base),'all'));
    score=max(Q{:,3:7},[],2); med=median(score);
    near(score,Q.Maximum_Mode1_5,'Fig. 10 random maxima');
    assert(all(Q.Global_Maximum+1e-10>=score));
    near(stats(k,:),[n height(Q) meta.config.seed+n max(pk) med 100*(1-max(pk)/med)],'Fig. 10 statistics');
    if meta.searchExecuted
        ix=f>=bands(k,1)&f<=bands(k,2);
        for j=1:2
            row=2*k-2+j;
            near(objectives(R(ix,j+2)),W{row,9:10},'Tuning search scores');
        end
        near(objectives(Y(:,4)),L{k,9:10},'Layout search scores');
        assert(strcmp(L.layout_rowwise(k),['L' char(base+48)]));
    end
end
for key={'count','spacing','mass_ratio'}
    stem=key{1}; peaks=zeros(5,5); freq=peaks;
    for j=1:5
        U=read(sprintf('%s_case%d',stem,min(j,4)));
        assert(all(isfinite(U),'all') && size(U,2)==7);
        near(U(:,1:2),data(1:N,2:3),'Sweep baseline');
        band=find(win(:,j)); [v,loc]=max(U(band,3:end),[],1);
        peaks(:,j)=v(:); freq(:,j)=f(band(loc));
    end
    near(peaks,read([stem '_window_peaks']),stem);
    near(freq,read([stem '_peak_frequencies_hz']),stem);
    if strcmp(stem,'count'), near(count,[(2:6).' peaks],'Table 3'); end
end
% The last sweep was the mass-ratio study.
mu=meta.config.massLevels(:); levels=[mu(1:end-1) mu(2:end)];
reduction=@(p) 100*(1-p(2:end,:)./p(1:end-1,:));
near(read('table04_full_precision'),[levels reduction(peaks)],'Raw reductions');
near(read('table04'),[levels reduction(round(peaks,6))],'Table 4');
fprintf('PASS: 16 images, five tables, all sweeps and %d independent permutations.\n',height(random));
if meta.searchExecuted, fprintf('PASS: all 24 coarse and fine search scores.\n'); end
end

function j=objectives(v)
p=@(x) max(x)*mean((x/max(x)).^100)^.01;
j=[p(v(1:6:end)),p(v)];
end

function near(a,b,name)
assert(isequal(size(a),size(b)) && all(abs(a-b)<=2e-8*(1+abs(b)),'all'), ...
    'Numerical check failed: %s',name);
end

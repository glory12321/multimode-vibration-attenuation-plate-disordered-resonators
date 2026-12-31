function S=paper_sweeps(P,c,which,out)
%PAPER_SWEEPS Four tuning cases. Solve only the group requested by the caller.
% which=3 (SM/MIM), 5 (count), 7 (spacing), 8 (mass fraction).
[Z,SM]=paper_impedance(c,P);
S.y=cell(1,4); S.peaks=zeros(5,5); S.peakHz=zeros(5,5);
nF=numel(P.f); edge=zeros(nF,5,4);
switch which
    case 3
        R=paper_sites(P,6,1);
        curves=paper_response(P,R,[SM Z]*(c.mu*P.mass/36),repmat(1:8,36,1));
        headers={'Frequency_Hz','Bare','SM','MIM'};
        name='fig03'; S.labels={'Bare plate','SM','MIM'};
    case 5
        name='count'; S.labels={'Bare plate','2 \times 2','3 \times 3','4 \times 4','5 \times 5','6 \times 6'};
        headers={'Frequency_Hz','Bare','n2','n3','n4','n5','n6'};
        for n=2:6
            R=paper_sites(P,n,1);
            Y=paper_response(P,R,Z*(c.mu*P.mass/n^2),repmat(1:4,n^2,1));
            edge(:,n-1,:)=reshape(Y,nF,1,4);
        end
    case 7
        name='spacing'; S.labels=[{'Bare plate'},compose('s = %.1f',c.spacing)];
        headers={'Frequency_Hz','Bare','s02','s04','s06','s08','s10'};
        for l=1:5
            R=paper_sites(P,6,c.spacing(l));
            Y=paper_response(P,R,Z*(c.mu*P.mass/36),repmat(1:4,36,1));
            edge(:,l,:)=reshape(Y,nF,1,4);
        end
    case 8
        name='mass_ratio'; S.labels=[{'Bare plate'},compose('\\mu = %.0f%%',100*c.massLevels)];
        headers={'Frequency_Hz','Bare','mu02','mu04','mu06','mu08','mu10'};
        R=paper_sites(P,6,1);
        Y=paper_response(P,R,kron(c.massLevels,Z)*(P.mass/36),repmat(1:20,36,1));
        for j=1:4, edge(:,:,j)=Y(:,j:4:20); end
    otherwise
        error('Unknown parameter group');
end
for j=1:4
    if which==3
        S.y{j}=[P.bare curves(:,[j j+4])];
    else
        S.y{j}=[P.bare edge(:,:,j)];
    end
    T=array2table([P.f S.y{j}],'VariableNames',headers);
    writetable(T,fullfile(out,sprintf('%s_case%d.csv',name,j)));
end
if which==3, return; end
% Modes 4 and 5 are evaluated using the same case-4 tuning.
for m=1:5
    y=S.y{min(4,m)}(:,2:end);
    band=find(P.windows(:,m));
    [v,k]=max(y(band,:),[],1);
    S.peaks(:,m)=v(:); S.peakHz(:,m)=P.f(band(k(:)));
end
hd={'Mode1','Mode2','Mode3','Mode4','Mode5'};
writetable(array2table(S.peaks,'VariableNames',hd),fullfile(out,[name '_window_peaks.csv']));
writetable(array2table(S.peakHz,'VariableNames',hd),fullfile(out,[name '_peak_frequencies_hz.csv']));
end

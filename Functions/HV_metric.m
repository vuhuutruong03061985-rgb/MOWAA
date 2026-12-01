function HV = HV_metric(A,R)
% Exact hypervolume in normalized objective space for two or three objectives.
HV = NaN;
if isempty(R) || size(R,2) > 3, return; end
HV = 0;
if isempty(A), return; end
HV = hypervolume(A,1.1*ones(1,size(A,2)));
end

function volume = hypervolume(A,reference)
A = A(all(A < reference,2),:);
volume = 0;
if isempty(A), return; end
if numel(reference) == 2
    A = sortrows(unique(A,'rows'),[1 2]);
    best = reference(2);
    for i = 1:size(A,1)
        if A(i,2) < best
            volume = volume+(reference(1)-A(i,1))*(best-A(i,2));
            best = A(i,2);
        end
    end
else
    cuts = unique([A(:,1);reference(1)]);
    for i = 1:numel(cuts)-1
        section = A(A(:,1) <= cuts(i),2:3);
        volume = volume+(cuts(i+1)-cuts(i))*hypervolume(section,reference(2:3));
    end
end
end

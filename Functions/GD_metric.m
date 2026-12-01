function GD = GD_metric(A,R)
% Root mean square distance from the normalized result to the reference front.
GD = NaN;
if isempty(A) || isempty(R), return; end

d = zeros(size(A,1),1);
for i = 1:size(A,1)
    d(i) = min(sum((R-A(i,:)).^2,2));
end
GD = sqrt(mean(d));
end

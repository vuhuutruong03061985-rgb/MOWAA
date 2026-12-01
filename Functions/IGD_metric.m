function IGD = IGD_metric(A,R)
% Mean distance from the normalized reference front to the nearest result.
IGD = NaN;
if isempty(A) || isempty(R), return; end

d = zeros(size(R,1),1);
for i = 1:size(R,1)
    d(i) = min(sum((A-R(i,:)).^2,2));
end
IGD = mean(sqrt(d));
end

function miu = weighted_centre(X,F,n,ids)
[N,M] = size(F);
centres = zeros(M,size(X,2));
for j = 1:M
    [~,order] = sortrows([F(:,j),ids,(1:N)'],[1 2 3]);
    idx = order(1:n);
    c = F(idx,j);
    if any(c < 0)
        scaled = c/max(abs(c));
        scaled = scaled-min(scaled);
    elseif max(c) > 0
        scaled = c/max(c);
    else
        scaled = zeros(n,1);
    end
    if sum(scaled) == 0
        w = ones(n,1)/n;
    else
        w = (1-scaled/sum(scaled))/(n-1);
        w = w/sum(w);
    end

    selected = X(idx,:);
    xscale = max(abs(selected),[],1);
    xscale(xscale == 0) = 1;
    Z = selected./xscale;
    z = w'*Z;
    centres(j,:) = min(max(z,min(Z,[],1)),max(Z,[],1)).*xscale;
end
miu = sum(centres/M,1);
end

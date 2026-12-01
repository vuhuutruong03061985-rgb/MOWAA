function REP = update_archive(REP,X,F,C,CV,ids,Nr,ngrid)
if ~isfield(REP,'pos')
    REP.pos = zeros(0,size(X,2));
    REP.pos_fit = zeros(0,size(F,2));
    REP.constraint = zeros(0,size(C,2));
    REP.CV = zeros(0,1);
    REP.EvaluationID = zeros(0,1);
    REP.age = zeros(0,1);
end
REP.pos = [REP.pos; X];
REP.pos_fit = [REP.pos_fit; F];
REP.constraint = [REP.constraint; C];
REP.CV = [REP.CV; CV];
REP.EvaluationID = [REP.EvaluationID; ids];
REP.age = [REP.age+1; zeros(size(X,1),1)];

% Keep the first copy of each decision vector, with archived entries first.
REP = take_rows(REP,isfinite(REP.CV));
[~,first] = unique(REP.pos,'rows','stable');
REP = take_rows(REP,first);
if any(REP.CV == 0)
    feasible = find(REP.CV == 0);
    F = REP.pos_fit(feasible,:);
    keep = true(length(feasible),1);
    for i = 1:length(feasible)
        keep(i) = ~any(all(F <= F(i,:),2) & any(F < F(i,:),2));
    end
    REP = take_rows(REP,feasible(keep));
else
    REP = take_rows(REP,REP.CV == min(REP.CV));
end

%% Archive pruning
REP.hv_contrib = box_volume(REP.pos_fit);
if size(REP.pos,1) > Nr
    crowd = crowding(REP.pos_fit);
    age = REP.age/(max(REP.age)+1e-12);
    box = REP.hv_contrib;
    box = (box-min(box))/(max(box)-min(box)+1e-12);
    score = 0.4*(1-crowd)+0.4*age+0.2*(1-box);
    [~,order] = sortrows([-score,(1:numel(score))'],[1 2]);
    keep = true(numel(score),1);
    keep(order(1:numel(score)-Nr)) = false;
    REP = take_rows(REP,keep);
    REP.hv_contrib = box_volume(REP.pos_fit);
end

%% Hypergrid
F = REP.pos_fit;
[N,M] = size(F);
grid = zeros(N,M);
for j = 1:M
    edges = linspace(min(F(:,j)),max(F(:,j)),ngrid+1);
    for i = 1:N
        bin = find(F(i,j) <= edges,1,'first');
        if isempty(bin), bin = ngrid+1; end
        grid(i,j) = max(1,bin-1);
    end
end
subs = num2cell(grid,1);
REP.grid_idx = sub2ind(ngrid*ones(1,M),subs{:});
end

function REP = take_rows(REP,rows)
fields = {'pos','pos_fit','constraint','CV','EvaluationID','age'};
for i = 1:numel(fields)
    name = fields{i};
    REP.(name) = REP.(name)(rows,:);
end
end

function box = box_volume(F)
range = max(F,[],1)-min(F,[],1);
range(range == 0) = 1;
Z = (F-min(F,[],1))./range;
box = prod(max(1.1-Z,0),2)+1e-12;
end

function value = crowding(F)
[N,M] = size(F);
d = zeros(N,1);
boundary = false(N,1);
for j = 1:M
    [v,order] = sort(F(:,j));
    span = v(end)-v(1);
    if span == 0, continue; end
    boundary(order([1,end])) = true;
    if N > 2
        d(order(2:end-1)) = d(order(2:end-1))+(v(3:end)-v(1:end-2))/span;
    end
end
value = zeros(N,1);
inner = ~boundary;
if any(inner) && max(d(inner)) > min(d(inner))
    value(inner) = (d(inner)-min(d(inner)))/(max(d(inner))-min(d(inner)));
end
value(boundary) = 1;
end

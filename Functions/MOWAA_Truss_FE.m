function [REP,FEs] = MOWAA_Truss_FE(fun,dim,nP,Nr,Max_It,MaxFEs,alpha,ngrid,lambda)
% One serial run using the truss study's penalised objectives.
assert(nP >= 4 && Nr >= 1 && Max_It >= 1 && MaxFEs >= nP, ...
    'Check population size, archive size, iteration limit and FE budget.');

%% Initial population
lb = zeros(1,dim);
ub = ones(1,dim);
X = zeros(nP,dim);
for i = 1:nP
    X(i,:) = rand(1,dim);
end
[F,C] = evaluate(fun,X);
FEs = nP;
ids = (1:nP)';
PBest_X = X;
PBest_F = F;
REP = update_truss_archive(struct(),X,F,C,ids,Nr,ngrid);

%% Main loop
beta = 1.5;
sigma1 = gamma(1+beta)*sin(pi*beta/2)/(beta*gamma(0.5+0.5*beta)*2^(0.5*beta-0.5));
for it = 1:Max_It
    nBatch = min(nP,MaxFEs-FEs);
    if nBatch == 0, break; end
    leader = select_leader(REP,lambda);
    GBest_X = REP.pos(leader,:);
    n = nP;
    if Max_It > 1
        n = max(4,min(nP,floor(nP-(nP-4)*(it-1)/(Max_It-1))));
    end
    miu = weighted_centre(X,F,n,ids);

    for i = 1:nBatch
        k1 = (alpha*rand-1)*sin(pi*it/Max_It);
        k2 = randi([1,3]);
        k3 = rand;
        if k1 < 0.5
            if k3 > 0.5
                for j = 1:dim
                    levy = normrnd(0,sigma1^2)/abs(normrnd(0,1))^(-beta);
                    X(i,j) = GBest_X(j)+levy;
                end
            else
                X(i,:) = lb+rand*(ub-lb);
            end
        else
            switch k2
                case 1
                    X(i,:) = rand*(miu-GBest_X)+rand*(miu-PBest_X(i,:))+rand*miu;
                case 2
                    X(i,:) = rand*(miu-GBest_X)+rand*GBest_X;
                case 3
                    X(i,:) = rand*(miu-PBest_X(i,:))+rand*PBest_X(i,:);
            end
        end
        X(i,:) = min(max(X(i,:),lb),ub);
    end

    rows = (1:nBatch)';
    ids(rows) = FEs+rows;
    [F(rows,:),C(rows,:)] = evaluate(fun,X(rows,:));
    FEs = FEs+nBatch;

    better = all(F <= PBest_F,2) & any(F < PBest_F,2);
    PBest_X(better,:) = X(better,:);
    PBest_F(better,:) = F(better,:);
    REP = update_truss_archive(REP,X(rows,:),F(rows,:),C(rows,:),ids(rows),Nr,ngrid);
end

%% Feasible final front
eligible = find(all(REP.constraint <= 0,2));
[~,order] = sortrows(REP.pos_fit(eligible,:),[1 2]);
eligible = eligible(order);
bestCompliance = cummin([Inf; REP.pos_fit(eligible,2)]);
keep = eligible(diff(bestCompliance) < 0);
REP = keep_rows(REP,keep);
REP.CV = sum(max(REP.constraint,0),2);
REP.section_index = max(1,ceil(41*REP.pos));
end

function [F,C] = evaluate(fun,X)
n = size(X,1);
F = zeros(n,2);
constraints = cell(n,1);
for i = 1:n
    [f,c] = fun(X(i,:)');
    assert(numel(f) == 2 && isreal(f) && all(isfinite(f(:))) && ...
        ~isempty(c) && isreal(c) && all(isfinite(c(:))), ...
        'The truss analysis returned invalid objectives or constraints.');
    F(i,:) = f(:)';
    constraints{i} = c(:)';
end
C = vertcat(constraints{:});
end

function REP = update_truss_archive(REP,X,F,C,ids,Nr,ngrid)
% Rank penalised objectives and retain the box scores computed before pruning.
if ~isfield(REP,'pos')
    REP.pos = zeros(0,size(X,2));
    REP.pos_fit = zeros(0,2);
    REP.constraint = zeros(0,size(C,2));
    REP.EvaluationID = zeros(0,1);
    REP.age = zeros(0,1);
end
keep = nondominated(F);
REP.pos = [REP.pos; X(keep,:)];
REP.pos_fit = [REP.pos_fit; F(keep,:)];
REP.constraint = [REP.constraint; C(keep,:)];
REP.EvaluationID = [REP.EvaluationID; ids(keep)];
REP.age = [REP.age+1; zeros(nnz(keep),1)];
REP.hv_contrib = zeros(size(REP.age));
REP.grid_idx = zeros(size(REP.age));
REP = keep_rows(REP,nondominated(REP.pos_fit));

F = REP.pos_fit;
lo = min(F,[],1);
span = max(F,[],1)-lo;
span(span == 0) = 1;
REP.hv_contrib = prod(max(1.1-(F-lo)./span,0),2)+1e-12;
if size(F,1) > Nr
    crowd = zeros(size(F,1),1);
    for j = 1:2
        [values,order] = sort(F(:,j));
        crowd(order) = crowd(order)+ ...
            ([values(2:end); Inf]-[Inf; values(1:end-1)])/(values(end)-values(1));
    end
    crowd(isnan(crowd)) = Inf;
    finite = isfinite(crowd);
    Cn = double(crowd == Inf);
    if any(finite)
        c = crowd(finite);
        Cn(finite) = (c-min(c))/(max(c)-min(c)+1e-12);
    end
    box = REP.hv_contrib;
    Bn = (box-min(box))/(max(box)-min(box)+1e-12);
    An = REP.age/(max(REP.age)+1e-12);
    score = 0.4*(1-Cn)+0.4*An+0.2*(1-Bn);
    [~,order] = sortrows([-score,(1:numel(score))'],[1 2]);
    keep = true(size(score));
    keep(order(1:numel(score)-Nr)) = false;
    REP = keep_rows(REP,keep);
end

F = REP.pos_fit;
bins = ones(size(F));
for j = 1:2
    edges = linspace(min(F(:,j)),max(F(:,j)),ngrid+1);
    bins(:,j) = max(1,sum(F(:,j) > edges,2));
end
REP.grid_idx = sub2ind([ngrid ngrid],bins(:,1),bins(:,2));
end

function keep = nondominated(F)
keep = true(size(F,1),1);
for i = 1:size(F,1)
    keep(i) = ~any(all(F <= F(i,:),2) & any(F < F(i,:),2));
end
end

function REP = keep_rows(REP,rows)
fields = fieldnames(REP);
for i = 1:numel(fields)
    name = fields{i};
    REP.(name) = REP.(name)(rows,:);
end
end

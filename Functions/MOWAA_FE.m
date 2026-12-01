function [REP,nfe] = MOWAA_FE(problem,lb,ub,nP,Nr,Max_It,MaxFEs,alpha,ngrid,lambda)
% Single MOWAA run with an objective-and-constraint evaluation budget.

%% Initial population
dim = length(lb);
X = min(max(CalDec(problem,Init(problem,nP)),lb),ub);
[fit,C,CV] = evaluate(problem,X);
assert(all(isfinite(CV)),'Invalid initial population.');
nfe = nP;
ids = (1:nP)';
PBest_X = X;
PBest_fit = fit;
PBest_C = C;
PBest_CV = CV;
PBest_ID = ids;
REP = update_archive(struct(),X,fit,C,CV,ids,Nr,ngrid);

%% Main loop
beta = 1.5;
sigma1 = gamma(1+beta)*sin(pi*beta/2)/(beta*gamma(0.5+0.5*beta)*2^(0.5*beta-0.5));
for it = 1:Max_It
    nBatch = min(nP,MaxFEs-nfe);
    if nBatch == 0, break; end
    h = select_leader(REP,lambda);
    GBest_X = REP.pos(h,:);
    n = nP;
    if Max_It > 1
        n = max(4,min(nP,floor(nP-(nP-4)*(it-1)/(Max_It-1))));
    end
    miu = weighted_centre(X,fit,n,ids);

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
        assert(all(isfinite(X(i,:))),'Nonfinite candidate position.');
    end

    rows = 1:nBatch;
    ids(rows) = nfe+rows';
    nfe = nfe+nBatch;
    X(rows,:) = min(max(CalDec(problem,X(rows,:)),lb),ub);
    [fit(rows,:),C(rows,:),CV(rows)] = evaluate(problem,X(rows,:));

    % Keep the personal best if the new evaluation is invalid.
    invalid = ~isfinite(CV);
    X(invalid,:) = PBest_X(invalid,:);
    fit(invalid,:) = PBest_fit(invalid,:);
    C(invalid,:) = PBest_C(invalid,:);
    CV(invalid) = PBest_CV(invalid);
    ids(invalid) = PBest_ID(invalid);

    better = CV < PBest_CV;
    feasible = CV == 0 & PBest_CV == 0;
    better(feasible) = all(fit(feasible,:) <= PBest_fit(feasible,:),2) & ...
        any(fit(feasible,:) < PBest_fit(feasible,:),2);
    PBest_X(better,:) = X(better,:);
    PBest_fit(better,:) = fit(better,:);
    PBest_C(better,:) = C(better,:);
    PBest_CV(better) = CV(better);
    PBest_ID(better) = ids(better);

    REP = update_archive(REP,X(rows,:),fit(rows,:),C(rows,:),CV(rows),ids(rows),Nr,ngrid);
end

fields = {'pos','pos_fit','constraint','CV','EvaluationID','age'};
feasible = REP.CV == 0;
front = struct();
for i = 1:numel(fields)
    name = fields{i};
    front.(name) = REP.(name)(feasible,:);
end
REP = front;
end

function [fit,C,CV] = evaluate(problem,X)
fit = CalObj(problem,X);
C = CalCon(problem,X);
CV = sum(max(C,0),2);
CV(any(~isfinite(fit),2) | any(~isfinite(C),2) | ~isfinite(CV)) = Inf;
end

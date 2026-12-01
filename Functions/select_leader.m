function h = select_leader(REP,lambda)
grid = zeros(size(REP.grid_idx));
cells = unique(REP.grid_idx);
for i = 1:numel(cells)
    inCell = REP.grid_idx == cells(i);
    grid(inCell) = 10/sum(inCell);
end
box = REP.hv_contrib;
grid = grid/(sum(grid)+1e-9);
box = box/(sum(box)+1e-9);
score = (1-lambda)*grid+lambda*box;
score = score/(sum(score)+1e-9);
cdf = cumsum(score);
h = find(rand*cdf(end) <= cdf,1,'first');
end

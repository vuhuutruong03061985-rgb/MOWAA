clear; clc;
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root,'Functions'),fullfile(root,'Public'));
addpath(genpath(fullfile(root,'Problems')));

%% Benchmark suites
prob = { ...
    @BT1, @BT2, @BT3, @BT4, @BT5, @BT6, @BT7, @BT8, @BT9, ... % BT (1-9)
    @CF1, @CF2, @CF3, @CF4, @CF5, @CF6, @CF7, @CF8, @CF9, @CF10, ... % CF (10-19)
    @DASCMOP1, @DASCMOP2, @DASCMOP3, @DASCMOP4, @DASCMOP5, @DASCMOP6, @DASCMOP7, @DASCMOP8, @DASCMOP9, ... % DASCMOP (20-28)
    @DOC1, @DOC2, @DOC3, @DOC4, @DOC5, @DOC6, @DOC7, @DOC8, @DOC9, ... % DOC (29-37)
    @IMOP1, @IMOP2, @IMOP3, @IMOP4, @IMOP5, @IMOP6, @IMOP7, @IMOP8, ... % IMOP (38-45)
    @LIRCMOP1, @LIRCMOP2, @LIRCMOP3, @LIRCMOP4, @LIRCMOP5, @LIRCMOP6, @LIRCMOP7, @LIRCMOP8, @LIRCMOP9, @LIRCMOP10, @LIRCMOP11, @LIRCMOP12, @LIRCMOP13, @LIRCMOP14, ... % LIRCMOP (46-59)
    @IMMOEA_F1, @IMMOEA_F2, @IMMOEA_F3, @IMMOEA_F4, @IMMOEA_F5, @IMMOEA_F6, @IMMOEA_F7, @IMMOEA_F8, @IMMOEA_F9, @IMMOEA_F10, ... % IMMOEA (60-69)
    @MOEADDE_F1, @MOEADDE_F2, @MOEADDE_F3, @MOEADDE_F4, @MOEADDE_F5, @MOEADDE_F6, @MOEADDE_F7, @MOEADDE_F8, @MOEADDE_F9, ... % MOEADDE (70-78)
    @MOEADM2M_F1, @MOEADM2M_F2, @MOEADM2M_F3, @MOEADM2M_F4, @MOEADM2M_F5, @MOEADM2M_F6, @MOEADM2M_F7, ... % MOEADM2M (79-85)
    @RMMEDA_F1, @RMMEDA_F10, @RMMEDA_F2, @RMMEDA_F3, @RMMEDA_F4, @RMMEDA_F5, @RMMEDA_F6, @RMMEDA_F7, @RMMEDA_F8, @RMMEDA_F9, ... % RMMEDA (86-95)
    @MW1, @MW2, @MW3, @MW4, @MW5, @MW6, @MW7, @MW8, @MW9, @MW10, @MW11, @MW12, @MW13, @MW14, ... % MW (96-109)
    @TREE1, @TREE2, @TREE3, @TREE4, @TREE5, @TREE6, ... % TREE (110-115)
    @UF1, @UF2, @UF3, @UF4, @UF5, @UF6, @UF7, @UF8, @UF9, @UF10, @UF11, @UF12, ... % UF (116-127)
    @VNT1, @VNT2, @VNT3, @VNT4, ... % VNT (128-131)
    @ZDT1, @ZDT2, @ZDT3, @ZDT4, @ZDT6, ... % ZDT (132-136)
    @DTLZ1, @DTLZ2, @DTLZ3, @DTLZ4, @DTLZ5, @DTLZ6, @DTLZ7, @DTLZ8, @DTLZ9, @C1_DTLZ1, @C1_DTLZ3, @C2_DTLZ2, @C3_DTLZ4, @CDTLZ2, @DTLZ5IM, @IDTLZ1, @IDTLZ2, @SDTLZ1, @SDTLZ2, ... % DTLZ (137-155)
    @MaF1, @MaF2, @MaF3, @MaF4, @MaF5, @MaF6, @MaF7, @MaF10, @MaF11, @MaF12, @MaF13, @MaF14, @MaF15, @MaF8, @MaF9, ... % MaF (156-170)
    @SMOP1, @SMOP2, @SMOP3, @SMOP4, @SMOP5, @SMOP6, @SMOP7, @SMOP8, @Sparse_NN, ... % Sparse (171-179)
    @WFG1, @WFG2, @WFG3, @WFG4, @WFG5, @WFG6, @WFG7, @WFG8, @WFG9, ... % WFG (180-188)
    @MLDMP, @MPDMP, ... % Distance (189-190)
    @LSMOP1, @LSMOP2, @LSMOP3, @LSMOP4, @LSMOP5, @LSMOP6, @LSMOP7, @LSMOP8, @LSMOP9 ... % LSMOP (191-199)
};

probnum = 1; % Select one benchmark from prob.
problem = prob{probnum};
name = func2str(problem);
references = load(fullfile(root,'Problems','ReferenceFronts.mat'),'PF');
if isfield(references.PF,name)
    Global = GLOBAL('-D',10,'-problem',problem);
    PF = references.PF.(name);
else
    Global = GLOBAL('-problem',problem);
    PF = PF(Global.problem,1000);
    if size(unique(PF,'rows'),1) < 2
        PF = zeros(0,Global.M);
    end
end
lb = Global.lower;
ub = Global.upper;

%% Initial control data
nP = 100;
Nr = 100;
Max_It = 600;
MaxFEs = 50000;
alpha = 2;
ngrid = 10;
lambda = 0.3;
assert(nP >= 4 && MaxFEs >= nP && Max_It >= 1, ...
    'Use at least four candidates and enough evaluations for initialisation.');

%% Run MOWAA
[REP,FEs] = MOWAA_FE(Global.problem,lb,ub,nP,Nr,Max_It,MaxFEs,alpha,ngrid,lambda);
A = REP.pos_fit;
Z = A;
R = PF;
if ~isempty(A) && ~isempty(PF)
    lo = min(PF,[],1);
    span = max(PF,[],1)-lo;
    span(span == 0) = 1;
    Z = (unique(A,'rows')-lo)./span;
    R = (unique(PF,'rows')-lo)./span;
end
HV = HV_metric(Z,R);
IGD = IGD_metric(Z,R);
GD = GD_metric(Z,R);
fprintf('%s | %d feasible front points | %d evaluations\n',name,size(A,1),FEs);

%% Plot the final front
plotTitle = sprintf('%s | IGD %.4g',name,IGD);
if isempty(A)
    plotTitle = [name ' | No feasible final front'];
elseif isempty(PF)
    plotTitle = [name ' | Reference front unavailable'];
end

figure('Name',name);
hold on
switch Global.M
    case 2
        hRef = plot(PF(:,1),PF(:,2),'r.');
        hA = plot(A(:,1),A(:,2),'b.','MarkerSize',12);
        xlabel('f_1');
        ylabel('f_2');
    case 3
        hRef = plot3(PF(:,1),PF(:,2),PF(:,3),'r.');
        hA = plot3(A(:,1),A(:,2),A(:,3),'b.','MarkerSize',12);
        xlabel('f_1');
        ylabel('f_2');
        zlabel('f_3');
        view(3);
    otherwise
        axesIndex = 1:Global.M;
        hRef = plot(axesIndex,PF.','Color',[0.8 0.2 0.2]);
        hA = plot(axesIndex,A.','Color',[0 0.45 0.74]);
        xlabel('Objective');
        ylabel('Objective value');
end
if ~isempty(PF) && ~isempty(A)
    legend([hRef(1),hA(1)],{'Reference PF','MOWAA'},'Location','best');
elseif ~isempty(PF)
    legend(hRef(1),'Reference PF','Location','best');
elseif ~isempty(A)
    legend(hA(1),'MOWAA','Location','best');
end
title(plotTitle,'Interpreter','none');
grid on
hold off

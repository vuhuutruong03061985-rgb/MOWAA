clear; clc;
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root,'Functions'),fullfile(root,'Truss'));

%% Initial control data
nP = 100;
Nr = 200;
Max_It = 1200;
MaxFEs = 100000;
alpha = 2;
ngrid = 10;
lambda = 0.3;
dim = 59;
reference = load(fullfile(root,'Truss','PF_942bar.mat'),'PF');
PF = reference.PF;

%% Run MOWAA
[REP,FEs] = MOWAA_Truss_FE(@f942barSI,dim,nP,Nr,Max_It,MaxFEs,alpha,ngrid,lambda);
A = REP.pos_fit;
lo = min(PF,[],1);
span = max(PF,[],1)-lo;
span(span == 0) = 1;
Z = (A-lo)./span;
R = (PF-lo)./span;
HV = HV_metric(Z,R);
IGD = IGD_metric(Z,R);
GD = GD_metric(Z,R);
fprintf('942-bar truss | %d feasible front points | %d evaluations\n',size(A,1),FEs);
fprintf('HV = %.6g | IGD = %.6g | GD = %.6g\n',HV,IGD,GD);

%% Plot the final front
figure('Name','942-bar truss');
plot(PF(:,1),PF(:,2),'r.','DisplayName','Reference PF');
hold on
if isempty(A)
    title('942-bar truss | No feasible final front');
else
    plot(A(:,1),A(:,2),'b.','MarkerSize',12,'DisplayName','MOWAA');
    title(sprintf('942-bar truss | IGD %.4g',IGD));
end
xlabel('Structural mass');
ylabel('Compliance');
legend('Location','best');
grid on
hold off

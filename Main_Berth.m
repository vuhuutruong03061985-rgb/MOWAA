% Evaluate one berth design with SAP2000.
clear berthCleanup f g;
clc;

% Edit the seven section dimensions in metres.
X = [0.40 0.90 0.70 0.90 0.70 3.00 1.00];
validateattributes(X,{'numeric'},{'real','finite','positive','size',[1 7]});

sapDir = 'C:\Program Files\Computers and Structures\SAP2000 24';
sapExe = fullfile(sapDir,'SAP2000.exe');
sapDll = fullfile(sapDir,'SAP2000v1.dll');
assert(isfile(sapExe) && isfile(sapDll),'Set sapDir to the SAP2000 24 installation folder.');
assert(~isempty(which('SM.App')),'Install SM Toolbox and add it to the MATLAB path.');

root = fileparts(mfilename('fullpath'));
modelDir = fullfile(root,'Structural_Model');
addpath(modelDir);

% SAP2000 evaluates a copy so the supplied model is preserved.
workDir = tempname;
mkdir(workDir);
modelCopy = fullfile(workDir,'Berth_main.sdb');
copyfile(fullfile(modelDir,'Berth_main.sdb'),modelCopy);

SM.App('sap');
SM.Ver('24');
sapObject = SM.Helper.CreateObject(sapExe,sapDll); %#ok<NASGU>
sapModel = SM.SapModel(); %#ok<NASGU>
SM.ApplicationStart('Visible',true);
berthCleanup = onCleanup(@() SM.ApplicationExit(false));

try
    ret = SM.File.OpenFile(modelCopy);
    assert(ret == 0,'Cannot open the model copy (SAP2000 status %d).',ret);
    [f,g] = Sap_Berth_0000_v2(X,1);
catch ME
    clear berthCleanup sapModel sapObject;
    rethrow(ME);
end
clear berthCleanup sapModel sapObject;

fprintf('Objective values after penalties [cost, displacement]: [%.8g, %.8g]\n',f(1),f(2));
fprintf('Displacement excess (mm): %.8g\n',g);

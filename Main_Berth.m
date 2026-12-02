% Edit the seven section dimensions in metres.
clear berthCleanup f g;
X = [0.40 0.90 0.70 0.90 0.70 3.00 1.00];
sapDir = 'C:\Program Files\Computers and Structures\SAP2000 24';

modelDir = fullfile(fileparts(mfilename('fullpath')),'Structural_Model');
addpath(modelDir);
workDir = tempname;
mkdir(workDir);
modelCopy = fullfile(workDir,'Berth_main.sdb');
copyfile(fullfile(modelDir,'Berth_main.sdb'),modelCopy);

SM.App('sap');
SM.Ver('24');
sapObject = SM.Helper.CreateObject(fullfile(sapDir,'SAP2000.exe'),fullfile(sapDir,'SAP2000v1.dll'));
sapModel = SM.SapModel();
SM.ApplicationStart('Visible',true);
berthCleanup = onCleanup(@() SM.ApplicationExit(false));

try
    ret = SM.File.OpenFile(modelCopy);
    assert(ret == 0,'Cannot open the model copy (SAP2000 status %d).',ret);
    [f,g] = Sap_Berth_0000_v2(X,1)
catch ME
    clear berthCleanup sapModel sapObject;
    rethrow(ME);
end
clear berthCleanup sapModel sapObject;

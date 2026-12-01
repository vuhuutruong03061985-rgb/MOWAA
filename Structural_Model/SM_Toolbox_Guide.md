# Using SM Toolbox with the berth model

SM Toolbox connects MATLAB to SAP2000 for the berth example. Use Windows with MATLAB and a licensed SAP2000 installation. The project model was saved in SAP2000 24.0.0. If you have access to the model under the applicable project conditions, place a copy named Berth_main.sdb in Structural_Model before running the example.

## Install SM Toolbox

1. Open the [SAP+MATLAB download page](https://www.mathworks.com/matlabcentral/fileexchange/79271-sap-matlab) and select **Download → Toolbox**.
2. Open the downloaded `.mltbx` file in MATLAB and complete the installation.
3. Run `which('SM.App')` in the MATLAB Command Window. It should return the path to the toolbox function. If it returns no path, check the toolbox installation in MATLAB.

See the [SM Toolbox author instructions](https://www.mathworks.com/matlabcentral/fileexchange/86073-sm-toolbox-version-7-0-0-instructions) for additional setup and API examples.

## Evaluate one set of berth dimensions

Set the MATLAB current folder to the MOWAA repository root and adjust `sapDir` to match your SAP2000 installation. The example opens a temporary copy of Berth_main.sdb, then calls [Sap_Berth_0000_v2.m](Sap_Berth_0000_v2.m) with the seven section dimensions in metres. The second argument `1` selects reinforcement design.

```matlab
modelDir = fullfile(pwd,'Structural_Model');
addpath(modelDir);

sapDir = 'C:\Program Files\Computers and Structures\SAP2000 24';
sapExe = fullfile(sapDir,'SAP2000.exe');
sapDll = fullfile(sapDir,'SAP2000v1.dll');
modelCopy = [tempname '.sdb'];
copyfile(fullfile(modelDir,'Berth_main.sdb'),modelCopy);

SM.App('sap');
SM.Ver('24');
sapObject = SM.Helper.CreateObject(sapExe,sapDll);
sapModel = SM.SapModel();
SM.ApplicationStart;
assert(SM.File.OpenFile(modelCopy) == 0,'Could not open the berth model copy.');

X = [0.4 0.9 0.7 0.9 0.7 3.0 1.0];
[f,g] = Sap_Berth_0000_v2(X,1)
SM.ApplicationExit(false);
```

The two columns of `f` contain the cost and displacement objective values after any penalties. The unpenalised objectives are expressed in USD and mm, respectively. The value `g` gives the amount in mm by which the largest absolute displacement component exceeds 30 mm, or zero when it is within that limit. A member-design failure adds a penalty to both objectives independently of `g`.

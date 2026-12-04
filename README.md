# MOWAA

Sequential MATLAB implementation of the Multiobjective Weighted Average Algorithm (MOWAA) for real-valued benchmarks. The script lists 199 problems from 21 benchmark suites.

## Run

In `Main_MOWAA.m`, the `prob` list groups benchmarks in the style of `MOWAA_04.m`. Set `probnum` to the position of the desired problem in this list. For example, `probnum = 47;` selects `LIRCMOP2`. Run `Main_MOWAA` for one run of the selected problem.

The 25 study problems use 10 decision variables and the reference fronts in `Problems/ReferenceFronts.mat`. The other problems use their native dimensions, bounds and reference fronts. The default settings are 100 candidates, a 100-solution archive, a transition coefficient of 2 and 50,000 function evaluations, including the initial population. For a short test, set `MaxFEs = 1000`. The movement schedule uses a 600-iteration horizon. Tested in MATLAB R2023b with Statistics and Machine Learning Toolbox.

After the run, `REP`, `HV`, `IGD`, `GD` and `FEs` are available in the MATLAB workspace. The figure uses a 2D or 3D objective plot or a parallel-coordinate plot for more than three objectives. Exact HV is available for two and three objectives. For TREE and Sparse_NN, the benchmark supplies no multi-point reference front, so the script plots the returned points and leaves the front-based indicators undefined.

Binary and permutation problems require different search operators. TREE uses the supplied `TREE_CalCon.p` evaluator.

`Main_MOWAA.m` normalizes both fronts using the reference front and calls `HV_metric.m`, `IGD_metric.m` and `GD_metric.m` directly. Each metric function accepts the normalized fronts.

## 942-bar truss

Open [Main_Truss942.m](Main_Truss942.m) in MATLAB and click **Run** for one sequential run. The model uses 59 groups with discrete section areas and checks member stresses against the 400 MPa limit. Each evaluation solves the truss in MATLAB, with the existing stress penalty applied during the search. The final plot and indicators use only feasible nondominated solutions and the reference front supplied for the 942-bar study.

The defaults are 100 candidates, a 200-solution archive, a transition coefficient of 2 and 100,000 function evaluations including initialisation. For a short run, set `MaxFEs = 1000` in the script. The run leaves `REP`, `HV`, `IGD`, `GD` and `FEs` in the workspace. `REP.section_index` contains the selected discrete section indices. This example runs without SAP2000 or SM Toolbox.

**Units.** The geometry in Fig. 2 of the manuscript is shown in metres (m). In the evaluator, section areas are specified in m², density in kg/m³, and the elastic modulus and allowable stress in Pa. The stored nodal coordinates are annotated in inches and passed directly to the finite-element solver. The final-front plot uses the objective values returned by the evaluator.

## Structural model

[Berth_main.sdb](Structural_Model/Berth_main.sdb) is the SAP2000 input model for Part 1 of the Bach Long Vi berth described in Section 5 of the manuscript. The model was saved in SAP2000 24.0.0.

[Sap_Berth_0000_v2.m](Structural_Model/Sap_Berth_0000_v2.m) evaluates candidate section dimensions using MATLAB, SAP2000 and the SM Toolbox. With SAP2000 connected through the SM Toolbox and a working copy of the model open, call `[f,g] = Sap_Berth_0000_v2(X,1)`. Each row of `X` contains the seven section dimensions in metres in the order shown in Tables 11 and 12. The function returns the penalised material cost and displacement in `f` and the positive displacement excess in `g`.

**Install SM Toolbox before running `Main_Berth`.** Download the [SM Toolbox installer from MATLAB Central](https://www.mathworks.com/matlabcentral/fileexchange/79271-sap-matlab) and follow the [installation guide](Structural_Model/SM_Toolbox_Guide.md) to verify that MATLAB can locate it.

Open [Main_Berth.m](Main_Berth.m) in MATLAB and click **Run** to evaluate the existing section dimensions. The SAP2000 window stays open after the evaluation so you can inspect the model and results. For another design, edit the seven dimensions in `X` in metres before running the script. The results remain in the MATLAB workspace as `f` and `g`. If SAP2000 24 is installed elsewhere, edit `sapDir` in the script.

## Benchmark attribution

The benchmark catalogue uses the legacy PlatEMO-derived classes and supporting datasets. The corresponding source notices and paper citations are retained in the benchmark functions. Please cite Ye Tian, Ran Cheng, Xingyi Zhang, and Yaochu Jin, “PlatEMO: A MATLAB Platform for Evolutionary Multi-Objective Optimization [Educational Forum],” IEEE Computational Intelligence Magazine, 12(4), 73–87, 2017, when using these evaluators.

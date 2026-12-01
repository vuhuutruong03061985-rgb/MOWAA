function [f,g] = Sap_Berth_0000_v2(X,desig)
c_design = desig == 1;
f = zeros(size(X,1),2);
g = zeros(size(X,1),1);

for i = 1:size(X,1)
    % Cap nhat tiet dien va cot thep cua coc va ba nhom dam.
    check_sap(SM.SetModelIsLocked(false),'Unlock model');
    check_sap(SM.PropFrame.SetRectangle('S_Pile','B30',X(i,1),X(i,1)),'Set S_Pile section');
    check_sap(SM.PropFrame.SetRebarColumn('S_Pile','A706','A706',1,0,0.07,0,4,4, ...
        '20d','10d',0.1,2,2,c_design),'Set S_Pile reinforcement');
    check_sap(SM.PropFrame.SetRectangle('H_Beam','B30',X(i,2),X(i,3)),'Set H_Beam section');
    check_sap(SM.PropFrame.SetRebarColumn('H_Beam','A706','A706',1,0,0.11,0,4,3, ...
        '16d','10d',0.1,4,3,c_design),'Set H_Beam reinforcement');
    check_sap(SM.PropFrame.SetRectangle('L_Beam','B30',X(i,4),X(i,5)),'Set L_Beam section');
    check_sap(SM.PropFrame.SetRebarColumn('L_Beam','A706','A706',1,0,0.11,0,6,3, ...
        '16d','10d',0.1,4,3,c_design),'Set L_Beam reinforcement');
    check_sap(SM.PropFrame.SetRectangle('Ex_Beam','B30',X(i,6),X(i,7)),'Set Ex_Beam section');
    check_sap(SM.PropFrame.SetRebarColumn('Ex_Beam','A706','A706',1,0,0.11,0,12,12, ...
        '14d','10d',0.1,2,2,c_design),'Set Ex_Beam reinforcement');

    % Phan tich va lay chuyen vi lon nhat (mm).
    check_sap(SM.Analyze.RunAnalysis(),'Run analysis');
    check_sap(SM.Results.Setup.DeselectAllCasesAndCombosForOutput(),'Clear output selection');
    check_sap(SM.Results.Setup.SetComboSelectedForOutput('COMBAO'),'Select COMBAO');
    [ret,n,~,~,~,~,~,U1,U2,U3] = SM.Results.JointDisplAbs('Diem',SM.eItemTypeElm.GroupElm);
    check_sap(ret,'Read displacement of group Diem');
    U = [U1(:); U2(:); U3(:)];
    assert(n >= 1 && numel(U) == 3*n && all(isfinite(U)), ...
        'MOWAA:Berth:Displacement','Missing or invalid displacement results for group Diem.');
    U = max(abs(U))*1000;

    % Thiet ke va kiem tra trang thai cua cac cau kien.
    check_sap(SM.DesignConcrete.StartDesign(),'Run concrete design');
    [ret,~,nFailed,~,issueFrames] = SM.DesignConcrete.VerifyPassed();
    check_sap(ret,'Verify concrete design');
    [ret,NoFr,frameNames] = SM.FrameObj.GetNameList();
    check_sap(ret,'Read frame names');
    assert(NoFr >= 1 && numel(frameNames) == NoFr, ...
        'MOWAA:Berth:FrameList','SAP2000 returned an invalid frame list.');

    % Khoi luong vat lieu theo tram tinh cuoi cung cua moi cau kien.
    Vs = 0; Vc = 0;
    missingCost = false;
    for ik = 1:NoFr
        fr = char(frameNames(ik));
        [ret,section] = SM.FrameObj.GetSection(fr);
        check_sap(ret,['Read section for frame ' fr]);
        if strcmpi(section,'None')
            continue
        end
        [ret,n,~,~,L,~,As] = SM.DesignConcrete.GetSummaryResultsColumn(fr);
        if ret ~= 0 || ~(n > 0) || isempty(L) || isempty(As) || ...
                ~isfinite(L(end)) || L(end) <= 0 || ~isfinite(As(end)) || As(end) < 0
            assert(nFailed > 0 && any(strcmp(fr,issueFrames)), ...
                'MOWAA:Berth:FrameDesign','Missing or invalid design results for frame %s (status %d).',fr,ret);
            missingCost = true;
            continue
        end
        [ret,A] = SM.PropFrame.GetSectProps(section);
        assert(ret == 0 && isscalar(A) && isfinite(A) && A > 0, ...
            'MOWAA:Berth:SectionArea','Missing or invalid section area for frame %s (status %d).',fr,ret);
        Vs = Vs + L(end)*As(end);
        Vc = Vc + L(end)*A;
    end

    W = Vc*46.25 + Vs*7849*0.57;
    if missingCost
        W = 1e6; % Chi phi quy uoc khi cau kien khong dat va thieu du lieu.
    end
    g(i) = max(U-30,0);
    f(i,:) = [W,U] + 1e6*g(i) + 1e6*(nFailed > 0);
end
end

function check_sap(ret,operation)
if ret ~= 0
    error('MOWAA:Berth:SAP2000','%s failed with SAP2000 status %d.',operation,ret);
end
end

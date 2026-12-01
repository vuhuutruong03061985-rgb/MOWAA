classdef GLOBAL < handle
    properties
        N          = 200;               % Population size
    end
    properties(SetAccess = ?PROBLEM)
        M;                              % Number of objectives
        D;                              % Number of decision variables
        lower;                          % Lower bound of each decision variable
        upper;                          % Upper bound of each decision variable
        encoding   = 'real';            % Encoding of the problem
    end
    properties(SetAccess = private)
        problem;            % Problem function
        PF;                             % True Pareto front
        parameter  = struct();      	% Parameters of functions specified by users
    end
    methods
        %% Constructor
        function obj = GLOBAL(varargin)
            obj.GetObj(obj);
            % Initialize the parameters which can be specified by users
            propertyStr = {'M','D','problem'};
            if nargin > 0
                IsString = find(cellfun(@ischar,varargin(1:end-1))&~cellfun(@isempty,varargin(2:end)));
                [~,Loc]  = ismember(varargin(IsString),cellfun(@(S)['-',S],propertyStr,'UniformOutput',false));
                for i = find(Loc)
                    obj.(varargin{IsString(i)}(2:end)) = varargin{IsString(i)+1};
                end
            end
            % Instantiate a problem object
            obj.problem = obj.problem();
            % Add the folders of the problem to the top of the search path
            addpath(fileparts(which(class(obj.problem))));
        end
        %% Obtain the parameter settings from user
        function varargout = ParameterSet(obj,varargin)
            CallStack = dbstack();
            caller    = CallStack(2).file;
            caller    = caller(1:end-2);
            varargout = varargin;
            if isfield(obj.parameter,caller)
                specified = ~cellfun(@isempty,obj.parameter.(caller));
                varargout(specified) = obj.parameter.(caller)(specified);
            end
        end
        %% Variable constraint
        function set.M(obj,value);obj.M = value;end
        function set.D(obj,value);obj.D = value;end
        function set.problem(obj,value);obj.problem = value;end
    end
    methods(Static)
        %% Get the current GLOBAL object
        function obj = GetObj(obj)
            persistent Global;
            if nargin > 0
                Global = obj;
            else
                obj = Global;
            end
        end
    end
end
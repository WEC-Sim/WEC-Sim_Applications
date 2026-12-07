giclassdef TestRM3UserDefinedForce < matlab.unittest.TestCase

    properties
        ProjectDir
        OriginalDir
        OriginalCGOffset
        OriginalPointOffset
        OriginalForce
        HadOriginalForce
        WasModelLoaded
        OriginalFigureVisibility
        ExistingFigures
    end

    methods (TestMethodSetup)
        function setupTest(testCase)
            testCase.OriginalDir = pwd;
            testFile = which('TestRM3UserDefinedForce');
            testCase.assertNotEmpty(testFile, ...
                'Cannot locate TestRM3UserDefinedForce.m.');

            testCase.ProjectDir = fileparts(testFile);
            cd(testCase.ProjectDir);

            testCase.OriginalFigureVisibility = ...
                get(groot, 'DefaultFigureVisible');
            testCase.ExistingFigures = findall(groot, 'Type', 'figure');
            set(groot, 'DefaultFigureVisible', 'off');

            testCase.WasModelLoaded = bdIsLoaded('RM3');
            if ~testCase.WasModelLoaded
                load_system(fullfile(testCase.ProjectDir, 'RM3.slx'));
            end

            testCase.OriginalCGOffset = get_param( ...
                'RM3/SWL to cg', 'TranslationCartesianOffset');
            testCase.OriginalPointOffset = get_param( ...
                'RM3/cg to point of application', ...
                'TranslationCartesianOffset');

            testCase.HadOriginalForce = evalin('base', ...
                'exist(''F_ext_b1'', ''var'') == 1');
            if testCase.HadOriginalForce
                testCase.OriginalForce = evalin('base', 'F_ext_b1');
            end
        end
    end

    methods (TestMethodTeardown)
        function restoreTest(testCase)
            if bdIsLoaded('RM3')
                set_param('RM3/SWL to cg', ...
                    'TranslationCartesianOffset', ...
                    testCase.OriginalCGOffset);
                set_param('RM3/cg to point of application', ...
                    'TranslationCartesianOffset', ...
                    testCase.OriginalPointOffset);
            end

            if testCase.HadOriginalForce
                assignin('base', 'F_ext_b1', testCase.OriginalForce);
            else
                evalin('base', 'clear F_ext_b1');
            end

            newFigures = setdiff( ...
                findall(groot, 'Type', 'figure'), testCase.ExistingFigures);
            if ~isempty(newFigures)
                close(newFigures);
            end
            set(groot, 'DefaultFigureVisible', ...
                testCase.OriginalFigureVisibility);

            if ~testCase.WasModelLoaded && bdIsLoaded('RM3')
                close_system('RM3', 0);
            end
            cd(testCase.OriginalDir);
        end
    end

    methods (Test)
        function testOffsetForceEquivalentToCoupleAtCG(testCase)
            testCase.assertTrue(isfile(fullfile( ...
                testCase.ProjectDir, 'wecSimInputFile.m')), ...
                'wecSimInputFile.m must be beside this test.');
            testCase.assertEqual(get_param('RM3/Constant', 'Value'), ...
                'F_ext_b1');
            testCase.assertEqual(get_param('RM3', 'FastRestart'), 'off', ...
                'Turn Fast Restart off before running this test.');

            % Rows: [rx ry rz Fx Fy Fz Mx My Mz].
            cases = [
                2 0 0      0     0 50000    0    0 0
                0 0 2  20000     0     0    0    0 0
                1 0 1  10000     0 30000    0 2000 0
            ];

            % Equivalent CG wrenches: M_CG = M_P + r x F.
            cgWrenches = [
                    0 0 50000    0 -100000 0
                20000 0     0    0   40000 0
                10000 0 30000    0  -18000 0
            ];

            offsets = zeros(8, 3);
            wrenches = zeros(8, 6);

            for c = 1:3
                offsetRun = 2*c;
                coupleRun = offsetRun + 1;
                offsets(offsetRun, :) = -cases(c, 1:3);
                wrenches(offsetRun, :) = cases(c, 4:9);
                wrenches(coupleRun, :) = cgWrenches(c, :);
            end

            % Zero-load baseline and deliberately incorrect moment sign.
            wrenches(8, :) = [0 0 50000 0 100000 0];

            posTol = [1e-5 1e-5 1e-5 1e-6 1e-6 1e-6];
            velTol = posTol;
            relTol = 1e-5;
            runs = cell(8, 1);

            % Capture verbose WEC-Sim output; don't show plot windows.
            for k = 1:8
                capturedOutput = evalc(sprintf( ...
                    '[runs{%d}, rampTime] = testCase.runCase(wrenches(%d,:), offsets(%d,:));', ...
                    k, k, k)); %#ok<NASGU>

                testCase.assertGreaterThanOrEqual(numel(runs{k}), 2);
                for b = 1:2
                    body = runs{k}(b);
                    t = body.time(:);
                    testCase.verifyTrue(all(isfinite(t)) && all(diff(t) > 0));
                    testCase.verifyGreaterThanOrEqual(t(end), 1.5*rampTime);
                    testCase.verifySize(body.position, [numel(t), 6]);
                    testCase.verifySize(body.velocity, [numel(t), 6]);
                    testCase.verifyTrue(all(isfinite(body.position(:))));
                    testCase.verifyTrue(all(isfinite(body.velocity(:))));
                end
            end

            % Offset-force and equivalent-CG-couple motion must agree.
            for c = 1:3
                for b = 1:2
                    a = runs{2*c}(b);
                    q = runs{2*c+1}(b);
                    testCase.verifyEqual(a.time, q.time, 'AbsTol', 1e-10);
                    testCase.verifyLessThanOrEqual( ...
                        errorRatio(a.position, q.position, posTol, relTol), 1);
                    testCase.verifyLessThanOrEqual( ...
                        errorRatio(a.velocity, q.velocity, velTol, relTol), 1);
                end
                fprintf('PASS: force/couple case %d\n', c);
            end

            % Verify the loads affect motion and the incorrect moment is detected.
            for c = 1:3
                testCase.verifyGreaterThan(errorRatio( ...
                    runs{2*c}(1).position, runs{1}(1).position, ...
                    posTol, relTol), 10);
            end
            testCase.verifyGreaterThan(errorRatio( ...
                runs{2}(1).position, runs{8}(1).position, ...
                posTol, relTol), 10);

            fprintf('PASS: baseline and wrong-sign controls\n');
        end
    end

    methods (Access = private)
        function [bodies, rampTime] = runCase(testCase, wrench, offset)
            % Initialize and simulate in base workspace so Simulink resolves
            % WEC-Sim variables such as body(1).centerGravity.
            projectDir = strrep(testCase.ProjectDir, '''', '''''');
            evalin('base', sprintf( ...
                'cd(''%s''); run(''initializeWecSim'');', projectDir));

            set_param('RM3/SWL to cg', ...
                'TranslationCartesianOffset', '-body(1).centerGravity');
            set_param('RM3/cg to point of application', ...
                'TranslationCartesianOffset', mat2str(offset, 17));

            assignin('base', 'rm3TestWrench', wrench);
            evalin('base', [ ...
                'F_ext_b1 = rm3TestWrench; clear output; ' ...
                'sim(simu.simMechanicsFile, [], simset(''SrcWorkspace'',''base'')); ' ...
                'run(''stopWecSim'');']);

            testCase.assertTrue(evalin('base', ...
                'exist(''output'', ''var'') == 1'), ...
                'WEC-Sim did not produce output.');
            bodies = evalin('base', 'output.bodies');
            rampTime = evalin('base', 'simu.rampTime');
        end
    end
end

function ratio = errorRatio(a, b, absTol, relTol)
assert(isequal(size(a), size(b)), 'Compared arrays differ in size.');
allowed = bsxfun(@plus, relTol .* max(abs(a), abs(b)), absTol);
ratio = max(abs(a(:) - b(:)) ./ allowed(:));
end
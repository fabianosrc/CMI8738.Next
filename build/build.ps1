[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
param (
    [ValidateSet('Validate', 'Inspect', 'Build', 'Clean', 'Test')]
    [string]$Action = 'Validate',

    [ValidateSet('All', 'Debug', 'Release')]
    [string]$Configuration = 'All',

    [switch]$RequireClean
)

$ErrorActionPreference = 'Stop'

if ($Action -ne 'Clean' -and ($WhatIfPreference -or $PSBoundParameters.ContainsKey('Confirm'))) {
    throw 'WhatIf and Confirm are supported only by the Clean action.'
}

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$project = Join-Path -Path $repositoryRoot -ChildPath 'src\driver\CMI8738.Next.Driver\CMI8738.Next.Driver.vcxproj'
$msbuild = (Get-Command MSBuild.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source

if (-not (Test-Path -LiteralPath $project -PathType Leaf)) {
    throw "Driver project not found: $project"
}

$configurations = if ($Configuration -eq 'All') {
    @('Debug', 'Release')
} else {
    @($Configuration)
}

$buildPlans = @()

if ($RequireClean -and $Action -ne 'Build') {
    throw '-RequireClean is only available with -Action Build.'
}

# Unit tests run in user mode and do not build or load the driver.
if ($Action -eq 'Test') {
    $testProject = Join-Path $repositoryRoot 'tests\unit\CMI8738.Next.UnitTests\CMI8738.Next.UnitTests.vcxproj'
    $runSettings = Join-Path $repositoryRoot 'tests\unit\UnitTests.runsettings'

    foreach ($file in @($testProject, $runSettings)) {
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
            throw "Required test file not found: $file"
        }
    }

    if (-not $env:VSINSTALLDIR) {
        throw 'Run Test from the Visual Studio Developer PowerShell.'
    }

    $vstest = Join-Path $env:VSINSTALLDIR 'Common7\IDE\CommonExtensions\Microsoft\TestWindow\vstest.console.exe'

    if (-not (Test-Path -LiteralPath $vstest -PathType Leaf)) {
        throw "VSTest not found: $vstest"
    }

    $testPlans = @()

    foreach ($config in $configurations) {
        Write-Host "Validating unit tests $config|x64..."

        $expected = [ordered]@{
            Configuration                = $config
            Platform                     = 'x64'
            WindowsTargetPlatformVersion = '10.0.28000.0'
            PlatformToolset              = 'v145'
            ConfigurationType            = 'DynamicLibrary'
            ProjectSubType               = 'NativeUnitTestProject'
        }

        $propertyNames = (@($expected.Keys) + @('OutDir', 'IntDir', 'TargetPath')) -join ','
        $arguments = @(
            $testProject
            '-nologo'
            "-p:Configuration=$config"
            '-p:Platform=x64'
            "-getProperty:$propertyNames"
            '-getItem:ClCompile,ProjectReference'
        )

        $output = & $msbuild @arguments

        if ($LASTEXITCODE -ne 0) {
            throw "Unit test MSBuild evaluation failed ($LASTEXITCODE): $($output -join [Environment]::NewLine)"
        }

        $result = ($output -join [Environment]::NewLine) | ConvertFrom-Json

        foreach ($key in $expected.Keys) {
            if ([string]$result.Properties.$key -ne [string]$expected[$key]) {
                throw "Unit tests $config|x64: $key expected '$($expected[$key])', found '$($result.Properties.$key)'."
            }
        }

        $expectedPaths = [ordered]@{
            OutDir     = Join-Path $repositoryRoot "artifacts\bin\unit-tests\x64\$config"
            IntDir     = Join-Path $repositoryRoot "artifacts\obj\unit-tests\x64\$config"
            TargetPath = Join-Path $repositoryRoot "artifacts\bin\unit-tests\x64\$config\CMI8738.Next.UnitTests.dll"
        }

        foreach ($key in $expectedPaths.Keys) {
            $actual = [string]$result.Properties.$key

            if (-not $actual -or -not [IO.Path]::IsPathRooted($actual) -or
                [IO.Path]::GetFullPath($actual).TrimEnd([char[]]'\/') -ne
                [IO.Path]::GetFullPath($expectedPaths[$key]).TrimEnd([char[]]'\/')
            ) {
                throw "Unexpected unit test $key for $($config): $actual"
            }
        }

        if (@($result.Items.ProjectReference | Where-Object { $null -ne $_ }).Count -gt 0) {
            throw 'The unit test project must not reference other projects at this stage.'
        }

        $sources = @($result.Items.ClCompile | Where-Object { $null -ne $_ })

        if ($sources.Count -eq 0) {
            throw 'No unit test sources found.'
        }

        foreach ($source in $sources) {
            if ($source.LanguageStandard -ne 'stdcpp17' -or
                $source.WarningLevel -ne 'Level4' -or
                $source.TreatWarningAsError -ne 'true'
            ) {
                throw "Unexpected compiler configuration for unit test source: $($source.Identity)"
            }
        }

        $testPlans += [pscustomobject]@{
            Configuration = $config
            TargetPath    = [string]$result.Properties.TargetPath
        }

        Write-Host "[OK] Unit tests $config|x64" -ForegroundColor Green
    }

    $runId = "{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), ([guid]::NewGuid().ToString('N').Substring(0, 8))
    $totalPassed = 0

    foreach ($plan in $testPlans) {
        $config = $plan.Configuration
        $logDirectory = Join-Path $repositoryRoot "artifacts\logs\unit-tests\x64\$config\$runId"
        $resultDirectory = Join-Path $repositoryRoot "artifacts\test-results\unit-tests\x64\$config\$runId"

        foreach ($directory in @($logDirectory, $resultDirectory)) {
            if (Test-Path -LiteralPath $directory) {
                throw "Unit test run directory already exists: $directory"
            }

            New-Item -ItemType Directory -Path $directory -ErrorAction Stop | Out-Null
        }

        $textLog = Join-Path $logDirectory 'build.log'
        $binaryLog = Join-Path $logDirectory 'build.binlog'
        $testLog = Join-Path $logDirectory 'test.log'
        $trx = Join-Path $resultDirectory 'unit-tests.trx'

        $buildArguments = @(
            $testProject
            '-nologo'
            "-p:Configuration=$config"
            '-p:Platform=x64'
            '-t:Build'
            '-m:1'
            '-nr:false'
            '-warnAsError'
            '-fl'
            "-flp:LogFile=$textLog;Verbosity=normal;Encoding=UTF-8"
            "-bl:$binaryLog;ProjectImports=None"
        )

        Write-Host "Building unit tests $config|x64..."
        & $msbuild @buildArguments

        if ($LASTEXITCODE -ne 0) {
            throw "Unit test build failed for $config|x64. See: $textLog"
        }

        $image = Get-Item -LiteralPath $plan.TargetPath -ErrorAction Stop

        if ($image.PSIsContainer -or $image.Length -le 0) {
            throw "Invalid unit test output: $($plan.TargetPath)"
        }

        $testArguments = @(
            $image.FullName
            "/Settings:$runSettings"
            '/Platform:x64'
            '/Logger:trx;LogFileName=unit-tests.trx'
            "/ResultsDirectory:$resultDirectory"
        )

        Write-Host "Running unit tests $config|x64..."
        & $vstest @testArguments 2>&1 | Tee-Object -FilePath $testLog | Out-Host

        if ($LASTEXITCODE -ne 0) {
            throw "Unit tests failed for $config|x64. See: $testLog"
        }

        if (-not (Test-Path -LiteralPath $trx -PathType Leaf)) {
            throw "Unit test report not found: $trx"
        }

        [xml]$report = Get-Content -LiteralPath $trx -Raw
        $counters = $report.SelectSingleNode("/*[local-name()='TestRun']/*[local-name()='ResultSummary']/*[local-name()='Counters']")

        if ($null -eq $counters) {
            throw "Unit test report does not contain result counters: $trx"
        }

        $total = [int]$counters.GetAttribute('total')
        $executed = [int]$counters.GetAttribute('executed')
        $passed = [int]$counters.GetAttribute('passed')

        if ($total -le 0 -or $executed -ne $total -or $passed -ne $total) {
            throw "Incomplete or unsuccessful tests for $config|x64: $passed passed, $executed executed, $total total. See: $trx"
        }

        $totalPassed += $passed
        Write-Host "[OK] Unit tests $config|x64 - $passed/$total passed" -ForegroundColor Green
        Write-Host "     Results: $trx"
        Write-Host "     Log: $testLog"
    }

    Write-Host "Unit tests completed. $totalPassed tests passed across $($testPlans.Count) configuration(s)." -ForegroundColor Green
    return
}

foreach ($config in $configurations) {
    Write-Host "Validating $config|x64..."

    $expected = [ordered]@{
        Configuration                = $config
        Platform                     = 'x64'
        WindowsTargetPlatformVersion = '10.0.28000.0'
        TargetVersion                = 'Windows10'
        DriverTargetPlatform         = 'Desktop'
        PlatformToolset              = 'WindowsKernelModeDriver10.0'
        ConfigurationType            = 'Driver'
        DriverType                   = 'WDM'
        SignMode                     = 'Off'
        EnableInf2cat                = 'false'
        SupportsPackaging            = 'false'
        EnableDeployment             = 'false'
        ImportToStore                = 'false'
        InstallMode                  = 'None'
        EnableVerifier               = 'false'
    }

    $propertyNames = (@($expected.Keys) + @(
        'WindowsSdkDir', '_NT_TARGET_VERSION', 'OutDir', 'IntDir', 'TargetPath',
        'BuildDependsOn', 'BuildCompileDependsOn', 'BuildLinkDependsOn'
    )) -join ','

    $arguments = @(
        $project
        '-nologo'
        "-p:Configuration=$config"
        '-p:Platform=x64'
        "-getProperty:$propertyNames"
        '-getItem:ClCompile,Inf,FilesToPackage'
    )

    $output = & $msbuild @arguments

    if ($LASTEXITCODE -ne 0) {
        throw "MSBuild evaluation failed ($LASTEXITCODE): $($output -join [Environment]::NewLine)"
    }

    $result = ($output -join [Environment]::NewLine) | ConvertFrom-Json

    foreach ($key in $expected.Keys) {
        if ([string]$result.Properties.$key -ne [string]$expected[$key]) {
            throw "$config|x64: $key expected '$($expected[$key])', found '$($result.Properties.$key)'."
        }
    }

    $ntTarget = [string]$result.Properties._NT_TARGET_VERSION

    if ($ntTarget -notmatch '^0x[0-9A-Fa-f]+$' -or [Convert]::ToUInt32($ntTarget.Substring(2), 16) -ne 0x0A00) {
        throw "Unexpected NT target version: $ntTarget"
    }

    $sdkHeader = Join-Path $result.Properties.WindowsSdkDir 'Include\10.0.28000.0\shared\sdkddkver.h'

    if (-not (Test-Path -LiteralPath $sdkHeader -PathType Leaf) -or
        -not (Select-String -LiteralPath $sdkHeader -Pattern '^\s*#\s*define\s+NTDDI_WIN10\s+0x0A000000\b' -Quiet)
    ) {
        throw "Could not confirm NTDDI_WIN10 in the installed SDK header: $sdkHeader"
    }

    $expectedPaths = [ordered]@{
        OutDir     = Join-Path $repositoryRoot "artifacts\bin\driver\x64\$config"
        IntDir     = Join-Path $repositoryRoot "artifacts\obj\driver\x64\$config"
        TargetPath = Join-Path $repositoryRoot "artifacts\bin\driver\x64\$config\CMI8738.Next.Driver.sys"
    }

    foreach ($key in $expectedPaths.Keys) {
        $actual = [string]$result.Properties.$key

        if (-not $actual -or -not [IO.Path]::IsPathRooted($actual) -or
            [IO.Path]::GetFullPath($actual).TrimEnd([char[]]'\/') -ne
            [IO.Path]::GetFullPath($expectedPaths[$key]).TrimEnd([char[]]'\/')
        ) {
            throw "Unexpected $key for $($config): $actual"
        }
    }

    if (@($result.Items.Inf | Where-Object { $null -ne $_ }).Count -gt 0 -or
        @($result.Items.FilesToPackage | Where-Object { $null -ne $_ }).Count -gt 0
    ) {
        throw 'Unexpected INF or packaging items.'
    }

    $sources = @($result.Items.ClCompile | Where-Object { $null -ne $_ })

    if ($sources.Count -ne 1 -or $sources[0].Identity -ne 'DriverEntry.cpp' -or
        $sources[0].LanguageStandard -ne 'stdcpp17' -or
        $sources[0].WarningLevel -ne 'Level4' -or
        $sources[0].TreatWarningAsError -ne 'true'
    ) {
        throw 'Unexpected compiler configuration or source list.'
    }

    $buildPlans += [pscustomobject]@{
        Configuration = $config
        OutDir        = [string]$result.Properties.OutDir
        IntDir        = [string]$result.Properties.IntDir
        TargetPath    = [string]$result.Properties.TargetPath
        Properties    = $result.Properties
    }

    Write-Host "[OK] $config|x64" -ForegroundColor Green
    Write-Host "     Output: $($result.Properties.TargetPath)"
}

Write-Host 'Configuration validation completed. No build targets were executed.' -ForegroundColor Green

if ($Action -eq 'Validate') {
    return
}

if ($Action -eq 'Clean') {
    $git = (Get-Command git.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
    $gitRoot = & $git -C $repositoryRoot rev-parse --show-toplevel
    $rootPath = [IO.Path]::GetFullPath($repositoryRoot).TrimEnd([char[]]'\/')

    if ($LASTEXITCODE -ne 0 -or [IO.Path]::GetFullPath([string]$gitRoot).TrimEnd([char[]]'\/') -ne $rootPath) {
        throw 'The script is not running against the expected Git repository.'
    }

    # Reject junctions, symbolic links and other reparse points on existing path components.
    function Assert-NoReparsePoint {
        param([Parameter(Mandatory = $true)][string]$Path)

        $current = [IO.Path]::GetFullPath($Path)
        $driveRoot = [IO.Path]::GetPathRoot($current)
        while ($current) {
            if (Test-Path -LiteralPath $current) {
                $item = Get-Item -LiteralPath $current -Force
                if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
                    throw "Reparse points are not supported by Clean: $current"
                }
            }

            if ($current.TrimEnd([char[]]'\/') -eq $driveRoot.TrimEnd([char[]]'\/')) {
                break
            }

            $parent = [IO.Path]::GetDirectoryName($current.TrimEnd([char[]]'\/'))
            if (-not $parent -or $parent -eq $current) {
                break
            }

            $current = $parent
        }
    }

    $runId = "{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), ([guid]::NewGuid().ToString('N'))
    $backupRoot = Join-Path $repositoryRoot "artifacts\clean-backups\$runId"

    Assert-NoReparsePoint -Path $backupRoot

    if (Test-Path -LiteralPath $backupRoot) {
        throw "Clean backup destination already exists: $backupRoot"
    }

    & $git -C $repositoryRoot check-ignore --no-index --quiet -- "artifacts/clean-backups/$runId"
    if ($LASTEXITCODE -ne 0) {
        throw 'The clean backup destination is not ignored by Git.'
    }

    $moves = @()

    # Prepare every operation before moving anything. Do not touch logs, sources or packages.
    foreach ($plan in $buildPlans) {
        foreach ($kind in @('bin', 'obj')) {
            $relative = "artifacts/$kind/driver/x64/$($plan.Configuration)"
            $source = Join-Path $repositoryRoot $relative
            $destination = Join-Path $backupRoot "$kind\driver\x64\$($plan.Configuration)"

            Assert-NoReparsePoint -Path $source
            Assert-NoReparsePoint -Path $destination

            $tracked = @(& $git -C $repositoryRoot ls-files -- $relative)
            if ($LASTEXITCODE -ne 0 -or $tracked.Count -gt 0) {
                throw "Clean refused: Git check failed or tracked files exist under $relative."
            }

            & $git -C $repositoryRoot check-ignore --no-index --quiet -- $relative
            if ($LASTEXITCODE -ne 0) {
                throw "Clean refused: the directory is not ignored by Git: $relative"
            }

            if (Test-Path -LiteralPath $source) {
                if (-not (Test-Path -LiteralPath $source -PathType Container)) {
                    throw "Clean expected a directory: $source"
                }

                if (Test-Path -LiteralPath $destination) {
                    throw "Clean backup destination already exists: $destination"
                }

                $moves += [pscustomobject]@{
                    Source      = $source
                    Destination = $destination
                }
            }
        }
    }

    if ($moves.Count -eq 0) {
        Write-Host 'No output directories to clean.' -ForegroundColor Green
        return
    }

    Write-Host "Clean backup: $backupRoot"

    $movedCount = 0
    foreach ($move in $moves) {
        if ($PSCmdlet.ShouldProcess($move.Source, "Move to '$($move.Destination)'")) {
            Assert-NoReparsePoint -Path $move.Source
            Assert-NoReparsePoint -Path $move.Destination

            if (Test-Path -LiteralPath $move.Destination) {
                throw "Clean backup destination already exists: $($move.Destination)"
            }

            $destinationParent = Split-Path -Parent $move.Destination
            New-Item -ItemType Directory -Path $destinationParent -Force -Confirm:$false | Out-Null
            Move-Item -LiteralPath $move.Source -Destination $move.Destination -Confirm:$false
            $movedCount++
            Write-Host "[OK] Archived: $($move.Source)"
        }
    }

    if ($movedCount -eq $moves.Count) {
        Write-Host 'Clean completed. Build logs and archived outputs were preserved.' -ForegroundColor Green
    } else {
        Write-Host "Clean not completed: $movedCount of $($moves.Count) directories moved."
    }

    return
}

# Require empty output and intermediate directories without deleting any files.
if ($Action -eq 'Build' -and $RequireClean) {
    foreach ($plan in $buildPlans) {
        foreach ($directory in @($plan.OutDir, $plan.IntDir)) {
            if (Test-Path -LiteralPath $directory) {
                if (-not (Test-Path -LiteralPath $directory -PathType Container) -or
                    (Get-ChildItem -LiteralPath $directory -Force | Select-Object -First 1)
                ) {
                    throw "Clean build requires an empty directory: $directory"
                }
            }
        }
    }
}

$runId = "{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), ([guid]::NewGuid().ToString('N').Substring(0, 8))

foreach ($plan in $buildPlans) {
    $config = $plan.Configuration
    $logDirectory = Join-Path $repositoryRoot "artifacts\logs\driver\x64\$config\$runId"
    New-Item -ItemType Directory -Path $logDirectory -ErrorAction Stop | Out-Null

    $commonArguments = @(
        $project
        '-nologo'
        "-p:Configuration=$config"
        '-p:Platform=x64'
    )

    if ($Action -eq 'Inspect') {
        $expandedProject = Join-Path $logDirectory 'expanded-project.xml'

        & $msbuild @commonArguments "-pp:$expandedProject"
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $expandedProject -PathType Leaf)) {
            throw "MSBuild preprocessing failed for $config|x64."
        }

        [xml]$document = Get-Content -LiteralPath $expandedProject -Raw
        $targets = $document.SelectNodes("//*[local-name()='Target']")
        $summary = foreach ($target in $targets) {
            $name = $target.GetAttribute('Name')
            if ($name -match '(?i)sign|catalog|inf2cat|package|deploy|install|cert|stampinf|^(Build|BuildCompile|BuildLink|BeforeBuild|AfterBuild)$') {
                [pscustomobject]@{
                    Name             = $name
                    Condition        = $target.GetAttribute('Condition')
                    DependsOnTargets = $target.GetAttribute('DependsOnTargets')
                    BeforeTargets    = $target.GetAttribute('BeforeTargets')
                    AfterTargets     = $target.GetAttribute('AfterTargets')
                }
            }
        }

        $inspectionFile = Join-Path $logDirectory 'target-review.json'
        $inspection = [ordered]@{
            Configuration         = "$config|x64"
            BuildDependsOn        = $plan.Properties.BuildDependsOn
            BuildCompileDependsOn = $plan.Properties.BuildCompileDependsOn
            BuildLinkDependsOn    = $plan.Properties.BuildLinkDependsOn
            Targets               = @($summary)
        }

        $inspection | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $inspectionFile -Encoding UTF8
        Write-Host "Inspection saved: $inspectionFile"
        Write-Host "Expanded project (local only): $expandedProject"
        continue
    }

    # Build only the validated driver project; no solution deployment or clean target.
    $textLog = Join-Path $logDirectory 'build.log'
    $binaryLog = Join-Path $logDirectory 'build.binlog'
    $buildArguments = $commonArguments + @(
        '-t:Build'
        '-m:1'
        '-nr:false'
        '-warnAsError'
        '-fl'
        "-flp:LogFile=$textLog;Verbosity=normal;Encoding=UTF-8"
        "-bl:$binaryLog;ProjectImports=None"
    )

    Write-Host "Building $config|x64..."
    & $msbuild @buildArguments

    if ($LASTEXITCODE -ne 0) {
        throw "Build failed for $config|x64. See: $textLog"
    }

    $image = Get-Item -LiteralPath $plan.TargetPath -ErrorAction Stop
    if ($image.PSIsContainer -or $image.Length -le 0) {
        throw "Invalid driver output: $($plan.TargetPath)"
    }

    # Verify PE signature and AMD64 machine type without executing the image.
    $reader = [IO.BinaryReader]::new([IO.File]::OpenRead($image.FullName))
    try {
        if ($reader.BaseStream.Length -lt 64 -or $reader.ReadUInt16() -ne 0x5A4D) {
            throw 'Invalid DOS header.'
        }

        $reader.BaseStream.Position = 0x3C
        $peOffset = $reader.ReadUInt32()
        if ($peOffset -lt 64 -or $peOffset -gt ($reader.BaseStream.Length - 6)) {
            throw 'Invalid PE header offset.'
        }

        $reader.BaseStream.Position = $peOffset
        if ($reader.ReadUInt32() -ne 0x00004550 -or $reader.ReadUInt16() -ne 0x8664) {
            throw 'The driver output is not an AMD64 PE image.'
        }
    } finally {
        $reader.Dispose()
    }

    foreach ($directory in @($plan.OutDir, $plan.IntDir)) {
        $unexpected = @(Get-ChildItem -LiteralPath $directory -File -Recurse -Force |
            Where-Object { $_.Extension -in @('.inf', '.cat', '.cer', '.pfx') })

        if ($unexpected.Count -gt 0) {
            throw "Unexpected packaging or certificate outputs: $($unexpected.FullName -join ', ')"
        }
    }

    $hash = (Get-FileHash -LiteralPath $image.FullName -Algorithm SHA256).Hash
    Write-Host "[OK] $config|x64 - AMD64 PE image" -ForegroundColor Green
    Write-Host "     Output: $($image.FullName)"
    Write-Host "     SHA256: $hash"
    Write-Host "     Log: $textLog"
}

if ($Action -eq 'Inspect') {
    Write-Host 'Target inspection completed. No build targets were executed.' -ForegroundColor Green
} else {
    Write-Host 'Build completed. No driver installation was requested.' -ForegroundColor Green
}

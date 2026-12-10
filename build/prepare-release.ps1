[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string] $Tag,
    [string] $OutputDirectory = 'artifacts',
    [switch] $ValidateVersionOnly
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repoRoot = Split-Path $PSScriptRoot -Parent

# Deliberate allowlist: adding a project to either solution must not publish it.
$projects = @(
    'Paradigm.WindowsAppSDK.Interfaces/Paradigm.WindowsAppSDK.Services.Interfaces.csproj'
    'Paradigm.WindowsAppSDK.Services.ApplicationInformation/Paradigm.WindowsAppSDK.Services.ApplicationInformation.csproj'
    'Paradigm.WindowsAppSDK.Services.Configuration/Paradigm.WindowsAppSDK.Services.Configuration.csproj'
    'Paradigm.WindowsAppSDK.Services.Dialog/Paradigm.WindowsAppSDK.Services.Dialog.csproj'
    'Paradigm.WindowsAppSDK.Services.FileStorage/Paradigm.WindowsAppSDK.Services.FileStorage.csproj'
    'Paradigm.WindowsAppSDK.Services.Localization/Paradigm.WindowsAppSDK.Services.Localization.csproj'
    'Paradigm.WindowsAppSDK.Services.LocalSettings/Paradigm.WindowsAppSDK.Services.LocalSettings.csproj'
    'Paradigm.WindowsAppSDK.Services.Logging/Paradigm.WindowsAppSDK.Services.Logging.csproj'
    'Paradigm.WindowsAppSDK.Services.MessageBus/Paradigm.WindowsAppSDK.Services.MessageBus.csproj'
    'Paradigm.WindowsAppSDK.Services.Navigation/Paradigm.WindowsAppSDK.Services.Navigation.csproj'
    'Paradigm.WindowsAppSDK.Services.Telemetry/Paradigm.WindowsAppSDK.Services.Telemetry.csproj'
    'Paradigm.WindowsAppSDK.ViewModels/Paradigm.WindowsAppSDK.ViewModels.csproj'
    'Paradigm.WindowsAppSDK.Xaml/Paradigm.WindowsAppSDK.Xaml.csproj'
)

if ($Tag -cnotmatch '^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z]+([.-][0-9A-Za-z]+)*)?$') {
    throw "Release tag '$Tag' must have the form v1.6.0 or v1.6.0-preview.1."
}
$version = $Tag.Substring(1)
[xml] $solution = Get-Content -LiteralPath (Join-Path $repoRoot 'src/Paradigm.WindowsAppSDK.slnx') -Raw
$solutionProjects = @($solution.SelectNodes('//Project/@Path') | ForEach-Object { $_.Value })

$packages = foreach ($relativePath in $projects) {
    if ($relativePath -cnotin $solutionProjects) {
        throw "Release project '$relativePath' is missing from Paradigm.WindowsAppSDK.slnx."
    }
    $projectPath = Join-Path $repoRoot "src/$relativePath"
    [xml] $project = Get-Content -LiteralPath $projectPath -Raw
    $projectVersion = $project.SelectSingleNode('/Project/PropertyGroup/Version')
    $generatePackage = $project.SelectSingleNode('/Project/PropertyGroup/GeneratePackageOnBuild')
    $notPackable = $project.SelectNodes('/Project/PropertyGroup/IsPackable') | Where-Object { $_.InnerText -eq 'false' }
    if (!$projectVersion -or $projectVersion.InnerText -cne $version) {
        throw "Release tag '$Tag' must match the Version in '$relativePath'."
    }
    if (!$generatePackage -or $generatePackage.InnerText -ne 'true' -or $notPackable) {
        throw "Release project '$relativePath' must generate a NuGet package on build."
    }
    $id = [IO.Path]::GetFileNameWithoutExtension($projectPath)
    [pscustomobject] @{
        Id = $id
        FileName = "$id.$version.nupkg"
        Source = Join-Path (Split-Path $projectPath -Parent) "bin/Release/$id.$version.nupkg"
    }
}

Write-Host "Validated $($packages.Count) release projects for $Tag."
if ($ValidateVersionOnly) {
    return
}

# Check every package before copying anything into the upload directory.
Add-Type -AssemblyName System.IO.Compression.ZipFile
foreach ($package in $packages) {
    $archive = [IO.Compression.ZipFile]::OpenRead($package.Source)
    try {
        $nuspecs = @($archive.Entries | Where-Object { $_.FullName -clike '*.nuspec' })
        if ($nuspecs.Count -ne 1) {
            throw "Expected exactly one nuspec in '$($package.Source)'."
        }
        $reader = [IO.StreamReader]::new($nuspecs[0].Open())
        try {
            [xml] $nuspec = $reader.ReadToEnd()
        }
        finally {
            $reader.Dispose()
        }
        if ($nuspec.package.metadata.id -cne $package.Id -or $nuspec.package.metadata.version -cne $version) {
            throw "Unexpected package ID or version in '$($package.Source)'."
        }
    }
    finally {
        $archive.Dispose()
    }
}

$destination = if ([IO.Path]::IsPathRooted($OutputDirectory)) { $OutputDirectory } else { Join-Path $repoRoot $OutputDirectory }
if ((Test-Path -LiteralPath $destination) -and @(Get-ChildItem -LiteralPath $destination -Force).Count -ne 0) {
    throw "Package output directory '$destination' must be empty."
}
New-Item -ItemType Directory -Path $destination -Force | Out-Null
foreach ($package in $packages) {
    Copy-Item -LiteralPath $package.Source -Destination (Join-Path $destination $package.FileName)
    Write-Host "Staged $($package.FileName)"
}

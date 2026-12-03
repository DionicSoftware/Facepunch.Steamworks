# Builds the Unity plugin DLLs of Facepunch.Steamworks from this source tree, in the file layout of the Unity/ folder
# of the release zip, which is the layout that HavenCraft uses in
# Assets/Plugins/Facepunch.Steamworks.2.4.1/Facepunch.Steamworks.2.4.1/Unity/.
#
# Usage (Windows PowerShell 5.1 or PowerShell 7 on any OS, needs the .NET SDK 6 or newer):
#   ./Dionic/Build-UnityPlugin.ps1
#   ./Dionic/Build-UnityPlugin.ps1 -UnityPluginDirectory "D:/Dionic/HavenCraft/Assets/Plugins/Facepunch.Steamworks.2.4.1/Facepunch.Steamworks.2.4.1/Unity"
#
# Without -UnityPluginDirectory the files go to Dionic/dist/Unity/. The .meta files in the Unity project are never touched:
# they hold the platform settings of each DLL.

param(
    [string]$UnityPluginDirectory = (Join-Path $PSScriptRoot "dist/Unity")
)

$ErrorActionPreference = "Stop"

$repositoryRoot = Split-Path $PSScriptRoot -Parent
$projectDirectory = Join-Path $repositoryRoot "Facepunch.Steamworks"
$buildDirectory = Join-Path $PSScriptRoot "dist/build"

# Unity's Mono loads net46 assemblies. The release zip uses the net46 build too.
$targetFramework = "net46"

# One build per platform. The Posix build is copied twice, because the Unity project has one DLL per OS (Linux and Mac),
# each with its own platform settings in its .meta file.
$unityFileNamesByPlatform = [ordered]@{
    "Win64" = @{ Dlls = @("Facepunch.Steamworks.Win64.dll"); Xml = "Facepunch.Steamworks.Win64.xml" }
    "Win32" = @{ Dlls = @("Facepunch.Steamworks.Win32.dll"); Xml = "Facepunch.Steamworks.Win32.xml" }
    "Posix" = @{ Dlls = @("Facepunch.Steamworks.PosixLinux.dll", "Facepunch.Steamworks.PosixMac.dll"); Xml = "Facepunch.Steamworks.Posix.xml" }
}

if (Test-Path $buildDirectory) {
    Remove-Item -Recurse -Force $buildDirectory
}
New-Item -ItemType Directory -Force $UnityPluginDirectory | Out-Null

foreach ($platform in $unityFileNamesByPlatform.Keys) {
    $projectFile = Join-Path $projectDirectory "Facepunch.Steamworks.$platform.csproj"
    $platformBuildDirectory = Join-Path $buildDirectory $platform
    # GeneratePackageOnBuild=false: the projects also pack a NuGet package on build, which we do not need.
    # ContinuousIntegrationBuild=true: the DLL gets /_/ instead of the local path of the PDB, so no user or folder names of the build machine ship with the game.
    # --no-incremental: the three projects share one obj folder, and a DLL that ships must not come from a stale incremental build.
    dotnet build $projectFile --configuration Release --framework $targetFramework -p:GeneratePackageOnBuild=false -p:ContinuousIntegrationBuild=true --no-incremental --output $platformBuildDirectory
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet build of $projectFile failed with exit code $LASTEXITCODE"
    }

    $builtDll = Join-Path $platformBuildDirectory "Facepunch.Steamworks.$platform.dll"
    $builtXml = Join-Path $platformBuildDirectory "Facepunch.Steamworks.$platform.xml"
    foreach ($unityDllName in $unityFileNamesByPlatform[$platform].Dlls) {
        Copy-Item $builtDll (Join-Path $UnityPluginDirectory $unityDllName) -Force
    }
    Copy-Item $builtXml (Join-Path $UnityPluginDirectory $unityFileNamesByPlatform[$platform].Xml) -Force
}

Write-Host ""
Write-Host "Unity plugin files in ${UnityPluginDirectory}:"
foreach ($platform in $unityFileNamesByPlatform.Keys) {
    $unityFileNames = $unityFileNamesByPlatform[$platform].Dlls + @($unityFileNamesByPlatform[$platform].Xml)
    foreach ($unityFileName in $unityFileNames) {
        $unityFile = Join-Path $UnityPluginDirectory $unityFileName
        $hash = (Get-FileHash -Algorithm SHA256 $unityFile).Hash
        Write-Host ("  {0,-42} {1}" -f $unityFileName, $hash)
    }
}

# Changelog

What this fork adds to upstream Facepunch.Steamworks 2.4.1. The newest change is at the top.
Each change is one pull request into `dionic/2.4.1`.

## GitHub Actions build of the Unity plugin

**Added**

- `Dionic/Build-UnityPlugin.ps1`: builds `net46` Release of the Win64, Win32 and Posix projects, and writes the DLL and XML files with the names of the release zip. The Posix build goes to both `PosixLinux.dll` and `PosixMac.dll`.
- `.github/workflows/dionic-unity-plugin.yml`: runs the script on GitHub Actions for each push to a `dionic/` branch and each pull request into one, and uploads the files as the artifact `Unity plugin`.
- `Dionic/README.md`: the branches, and how to build.

**Why:** HavenCraft's DLLs come from a CI build, not from a build on one developer's machine.

**In upstream:** no. Only for this fork.

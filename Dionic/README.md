# Dionic Software fork of Facepunch.Steamworks

This fork holds the changes that HavenCraft needs in Facepunch.Steamworks, and a script that builds the Unity plugin DLLs from source.
Everything that is ours is in this `Dionic/` folder, in `.github/workflows/dionic-unity-plugin.yml`, and in the commits listed below.

## Branches

- `master`: upstream Facepunch master, without our changes. Update it with GitHub's "Sync fork".
- `dionic/2.4.1`: upstream tag `2.4.1` (the version that HavenCraft uses) and our changes. HavenCraft's DLLs come from this branch.

Make each change with a pull request into `dionic/2.4.1`, and add it to the table below.
When HavenCraft updates Facepunch to version X, make the branch `dionic/X` from the upstream tag X,
and cherry-pick the changes from the table that X does not have yet.

## Changes against upstream 2.4.1

| Change | Why | In upstream? |
| --- | --- | --- |
| `SteamUtils.ShowFloatingGamepadTextInput`, `SteamUtils.DismissFloatingGamepadTextInput` and the event `SteamUtils.OnFloatingGamepadTextInputDismissed` are public. | On a Steam Deck, a text field opens the Steam keyboard. 2.4.1 has the internal calls and the callback struct, but the public wrapper is commented out. | No, not in master on 2026-12-03. Upstream PR #720 also adds it, open since 2023. |

## Build the Unity plugin

You need the .NET SDK 6 or newer, and PowerShell (Windows PowerShell 5.1, or PowerShell 7 on macOS and Linux).

```
./Dionic/Build-UnityPlugin.ps1 -UnityPluginDirectory "<HavenCraft>/Assets/Plugins/Facepunch.Steamworks.2.4.1/Facepunch.Steamworks.2.4.1/Unity"
```

Without `-UnityPluginDirectory`, the files go to `Dionic/dist/Unity/`.

The script builds `net46` Release of the Win64, Win32 and Posix projects, and writes the files with the names of the release zip:

| Build | Unity files |
| --- | --- |
| Win64 | `Facepunch.Steamworks.Win64.dll`, `Facepunch.Steamworks.Win64.xml` |
| Win32 | `Facepunch.Steamworks.Win32.dll`, `Facepunch.Steamworks.Win32.xml` |
| Posix | `Facepunch.Steamworks.PosixLinux.dll` and `Facepunch.Steamworks.PosixMac.dll` (the same file), `Facepunch.Steamworks.Posix.xml` |

It does not write `.meta` files. Keep the `.meta` files in the Unity project: they hold the platform settings of each DLL.
At the end, the script prints the SHA256 of each file.

### From CI

The workflow "Dionic Unity plugin" runs the script for each push to a `dionic/` branch and for each pull request into one.
Download the artifact `Unity plugin` of the run to get the files without a local build.

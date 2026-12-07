# Changelog

What this fork adds to upstream Facepunch.Steamworks 2.4.1. The newest change is at the top.
Each change is one pull request into `dionic/2.4.1`.

## Steam floating keyboard API

**Added** in `SteamUtils`:

- `ShowFloatingGamepadTextInput( TextInputMode mode, int left, int top, int width, int height )`: opens Steam's floating keyboard next to a text field.
- `DismissFloatingGamepadTextInput()`: closes it.
- The event `OnFloatingGamepadTextInputDismissed`: Steam closed the keyboard (the player closed it or pressed Enter).

**Why:** on a Steam Deck, a text field in HavenCraft opens the Steam keyboard, so the player does not have to press Steam+X.
2.4.1 already has the internal calls and the callback struct `FloatingGamepadTextInputDismissed_t`, but the public wrapper is commented out.

**In upstream:** no, not in master on 2026-12-03. Upstream PR [#720](https://github.com/Facepunch/Facepunch.Steamworks/pull/720) also adds it, open since 2023.

## GitHub Actions build of the Unity plugin

**Added**

- `Dionic/Build-UnityPlugin.ps1`: builds `net46` Release of the Win64, Win32 and Posix projects, and writes the DLL and XML files with the names of the release zip. The Posix build goes to both `PosixLinux.dll` and `PosixMac.dll`.
- `.github/workflows/dionic-unity-plugin.yml`: runs the script on GitHub Actions for each push to a `dionic/` branch and each pull request into one, and uploads the files as the artifact `Unity plugin`.
- `Dionic/README.md`: the branches, and how to build.

**Why:** HavenCraft's DLLs come from a CI build, not from a build on one developer's machine.

**In upstream:** no. Only for this fork.

# OpenClaw NightShift

Windows 11 companion package for running the OpenClaw source build with the NightShift launcher.

## Download

The full ZIP package is intended to be published as a GitHub Release asset. It is not included in this repository's source history because it is a large binary archive.

## Upload a release from Windows

Install GitHub CLI, sign in with `gh auth login`, then run the following in the folder containing the ZIP:

```powershell
gh release create v4.0 .\OpenClaw_NightShift_Integrated_Source_v4.0.zip --repo kalyansorout101-ctrl/OpenClaw --title "OpenClaw NightShift v4.0" --notes "OpenClaw NightShift integrated source package."
```

If the browser release-asset uploader fails, this command uploads the asset directly through GitHub CLI.

## Important

This repository currently provides project information only. The full ZIP is not uploaded until it appears under the Releases page.

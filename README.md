# OpenClaw NightShift

Windows 11 companion package for running the bundled OpenClaw source build with the NightShift launcher.

## Current package

- Version: **v4.0.1**
- Archive: `OpenClaw_NightShift_Integrated_Source_v4.0.1.zip`
- The archive passed ZIP integrity testing (69,862 entries; no corrupt members found).
- The bootstrap and documentation were updated for v4.0.1.
- Windows PowerShell execution, full source compilation, live Gateway startup, and provider/model smoke tests are still pending on a Windows 11 machine.

## Publish the full ZIP as a GitHub Release asset

The full ZIP is a large binary archive and is not stored in this repository's source history. The connected GitHub file tools can update text/source files, but do not expose the binary release-asset upload operation.

To publish the archive from a Windows PC with GitHub CLI installed and authenticated, run this from the folder containing the ZIP:

```powershell
gh release create v4.0.1 .\OpenClaw_NightShift_Integrated_Source_v4.0.1.zip --repo kalyansorout101-ctrl/OpenClaw --title "OpenClaw NightShift v4.0.1" --notes "Integrated source package. ZIP integrity checked; Windows runtime and live Gateway tests remain outstanding."
```

If the release does not exist, this command creates it and uploads the ZIP as a release asset.

## Important

Do not describe this as a tested Windows installer until the Windows build and live Gateway checks have passed.

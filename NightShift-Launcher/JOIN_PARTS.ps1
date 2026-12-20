$ErrorActionPreference = "Stop"
$folder = Split-Path -Parent $MyInvocation.MyCommand.Path
$parts = Get-ChildItem -LiteralPath $folder -Filter "OpenClaw-v4.0.part*" | Sort-Object Name
if (-not $parts) { throw "No part files found. Download all parts into this folder first." }
$destination = Join-Path $folder "OpenClaw_NightShift_Integrated_Source_v4.0_REBUILT.zip"
$out = [System.IO.File]::Create($destination)
try { foreach ($part in $parts) { $input = [System.IO.File]::OpenRead($part.FullName); try { $input.CopyTo($out) } finally { $input.Dispose() } } } finally { $out.Dispose() }
Write-Host "Rebuilt: $destination"

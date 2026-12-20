param([string]$ZipPath = "", [string]$Tag = "v4.0-parts", [int]$ChunkSizeMB = 90)
$ErrorActionPreference = "Stop"
if (-not $ZipPath) { $ZipPath = Read-Host "Full path to the 231 MB OpenClaw ZIP" }
if (-not (Test-Path -LiteralPath $ZipPath -PathType Leaf)) { throw "ZIP file not found." }
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw "Install GitHub CLI: winget install --id GitHub.cli -e" }
& gh auth status
if ($LASTEXITCODE -ne 0) { throw "Sign in first using gh auth login." }
$source = (Resolve-Path -LiteralPath $ZipPath).Path
$folder = Join-Path (Split-Path $source -Parent) "OpenClaw-v4.0-parts"
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$chunkBytes = [long]$ChunkSizeMB * 1MB
$buffer = New-Object byte[] (4MB)
$input = [System.IO.File]::OpenRead($source)
try {
  $part = 0
  while ($input.Position -lt $input.Length) {
    $part++
    $outPath = Join-Path $folder ("OpenClaw-v4.0.part{0:D3}" -f $part)
    $output = [System.IO.File]::Create($outPath)
    try {
      $remaining = [Math]::Min($chunkBytes, $input.Length - $input.Position)
      while ($remaining -gt 0) {
        $read = $input.Read($buffer, 0, [int][Math]::Min($buffer.Length, $remaining))
        if ($read -le 0) { throw "Unexpected end of ZIP." }
        $output.Write($buffer, 0, $read)
        $remaining -= $read
      }
    } finally { $output.Dispose() }
    Write-Host "Created $outPath"
  }
} finally { $input.Dispose() }
$parts = @(Get-ChildItem -LiteralPath $folder -Filter "OpenClaw-v4.0.part*" | Sort-Object Name)
@("OpenClaw NightShift v4.0 split archive", "Parts: $($parts.Count)", "Download every .part file and run JOIN_PARTS.ps1.") | Set-Content (Join-Path $folder "README.txt") -Encoding UTF8
$join = @'
$ErrorActionPreference = "Stop"
$folder = Split-Path -Parent $MyInvocation.MyCommand.Path
$parts = Get-ChildItem -LiteralPath $folder -Filter "OpenClaw-v4.0.part*" | Sort-Object Name
if (-not $parts) { throw "No part files found." }
$destination = Join-Path $folder "OpenClaw_NightShift_Integrated_Source_v4.0_REBUILT.zip"
$out = [System.IO.File]::Create($destination)
try { foreach ($part in $parts) { $input = [System.IO.File]::OpenRead($part.FullName); try { $input.CopyTo($out) } finally { $input.Dispose() } } } finally { $out.Dispose() }
Write-Host "Rebuilt $destination"
'@
$join | Set-Content (Join-Path $folder "JOIN_PARTS.ps1") -Encoding UTF8
& gh release create $Tag --repo kalyansorout101-ctrl/OpenClaw --title "OpenClaw NightShift v4.0 split archive" --notes "Download every .part asset and JOIN_PARTS.ps1 to reconstruct the ZIP."
if ($LASTEXITCODE -ne 0) { throw "Release creation failed. Check whether the tag already exists." }
$assets = @($parts | ForEach-Object { $_.FullName }) + @((Join-Path $folder "README.txt"), (Join-Path $folder "JOIN_PARTS.ps1"))
& gh release upload $Tag @assets --repo kalyansorout101-ctrl/OpenClaw
if ($LASTEXITCODE -ne 0) { throw "Local chunks created, but upload failed." }
Write-Host "Release uploaded: https://github.com/kalyansorout101-ctrl/OpenClaw/releases/tag/$Tag"

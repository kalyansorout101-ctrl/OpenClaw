Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent (Split-Path -Parent $PSCommandPath)
$dir = Join-Path $env:LOCALAPPDATA 'OpenClaw-Full-NightShift\credentials'
$keyFile = Join-Path $dir 'provider-key.dpapi'
$providerFile = Join-Path $dir 'provider.txt'
$baseUrlFile = Join-Path $dir 'omniroute-base-url.txt'
$modelFile = Join-Path $dir 'omniroute-model.txt'

$f = New-Object Windows.Forms.Form
$f.Text = 'OpenClaw NightShift - Quick Start'
$f.StartPosition = 'CenterScreen'
$f.Size = New-Object Drawing.Size(520, 430)
$f.FormBorderStyle = 'FixedDialog'
$f.MaximizeBox = $false
$f.TopMost = $true

function AddLabel($text, $x, $y, $w, $h, $size = 9) {
    $l = New-Object Windows.Forms.Label
    $l.Text = $text
    $l.Location = New-Object Drawing.Point($x, $y)
    $l.Size = New-Object Drawing.Size($w, $h)
    $l.Font = New-Object Drawing.Font('Segoe UI', $size)
    $f.Controls.Add($l)
    return $l
}

AddLabel 'Connect your AI provider' 24 18 450 34 16
AddLabel 'Choose a provider, enter its key, then start OpenClaw.' 26 55 455 32

AddLabel 'AI provider' 27 91 120 22
$c = New-Object Windows.Forms.ComboBox
$c.DropDownStyle = 'DropDownList'
[void]$c.Items.AddRange([object[]]@('Google Gemini', 'Groq', 'OpenRouter', 'OpenAI', 'Anthropic', 'OmniRoute'))
$c.SelectedIndex = 0
$c.Location = New-Object Drawing.Point(27, 115)
$c.Size = New-Object Drawing.Size(450, 28)
$f.Controls.Add($c)

AddLabel 'API key' 27 151 120 22
$k = New-Object Windows.Forms.TextBox
$k.Location = New-Object Drawing.Point(27, 175)
$k.Size = New-Object Drawing.Size(450, 27)
$k.UseSystemPasswordChar = $true
$f.Controls.Add($k)

$baseLabel = AddLabel 'OmniRoute base URL' 27 211 200 20
$baseBox = New-Object Windows.Forms.TextBox
$baseBox.Location = New-Object Drawing.Point(27, 233)
$baseBox.Size = New-Object Drawing.Size(450, 25)
$baseBox.Text = 'http://127.0.0.1:20128/v1'
$f.Controls.Add($baseBox)

$modelLabel = AddLabel 'Model ID (auto uses OmniRoute routing)' 27 265 360 20
$modelBox = New-Object Windows.Forms.TextBox
$modelBox.Location = New-Object Drawing.Point(27, 287)
$modelBox.Size = New-Object Drawing.Size(450, 25)
$modelBox.Text = 'auto'
$f.Controls.Add($modelBox)

$r = New-Object Windows.Forms.CheckBox
$r.Text = 'Remember this key encrypted for my Windows account'
$r.Checked = $true
$r.Location = New-Object Drawing.Point(27, 323)
$r.Size = New-Object Drawing.Size(450, 24)
$f.Controls.Add($r)

$b = New-Object Windows.Forms.Button
$b.Text = 'Start OpenClaw'
$b.Location = New-Object Drawing.Point(340, 357)
$b.Size = New-Object Drawing.Size(137, 34)
$b.DialogResult = 'OK'
$f.AcceptButton = $b
$f.Controls.Add($b)

$x = New-Object Windows.Forms.Button
$x.Text = 'Cancel'
$x.Location = New-Object Drawing.Point(245, 357)
$x.Size = New-Object Drawing.Size(85, 34)
$x.DialogResult = 'Cancel'
$f.CancelButton = $x
$f.Controls.Add($x)

function Update-ProviderFields {
    $show = ($c.SelectedItem -eq 'OmniRoute')
    $baseLabel.Visible = $show
    $baseBox.Visible = $show
    $modelLabel.Visible = $show
    $modelBox.Visible = $show
}
$c.add_SelectedIndexChanged({ Update-ProviderFields })

if ((Test-Path $keyFile) -and (Test-Path $providerFile)) {
    try {
        $p = (Get-Content $providerFile -Raw).Trim()
        $names = @{
            google = 'Google Gemini'
            groq = 'Groq'
            openrouter = 'OpenRouter'
            openai = 'OpenAI'
            anthropic = 'Anthropic'
            omniroute = 'OmniRoute'
        }
        if ($names.ContainsKey($p)) { $c.SelectedItem = $names[$p] }
        if (($p -eq 'omniroute') -and (Test-Path $baseUrlFile)) {
            $baseBox.Text = (Get-Content $baseUrlFile -Raw).Trim()
        }
        if (($p -eq 'omniroute') -and (Test-Path $modelFile)) {
            $modelBox.Text = (Get-Content $modelFile -Raw).Trim()
        }
        $sec = ConvertTo-SecureString (Get-Content $keyFile -Raw).Trim()
        $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
        try {
            $k.Text = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
        } finally {
            [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
        }
    } catch {
        $k.Clear()
    }
}
Update-ProviderFields

if ($f.ShowDialog() -ne [Windows.Forms.DialogResult]::OK) { exit 0 }

$plain = $k.Text.Trim()
if (!$plain) {
    [Windows.Forms.MessageBox]::Show('Paste your API key before starting.', 'API key required') | Out-Null
    exit 2
}

$id = switch ($c.SelectedItem.ToString()) {
    'Google Gemini' { 'google' }
    'Groq' { 'groq' }
    'OpenRouter' { 'openrouter' }
    'OpenAI' { 'openai' }
    'Anthropic' { 'anthropic' }
    'OmniRoute' { 'omniroute' }
}
$envName = switch ($id) {
    google { 'GEMINI_API_KEY' }
    groq { 'GROQ_API_KEY' }
    openrouter { 'OPENROUTER_API_KEY' }
    openai { 'OPENAI_API_KEY' }
    anthropic { 'ANTHROPIC_API_KEY' }
    omniroute { 'CUSTOM_API_KEY' }
}

$omniBaseUrl = $null
$omniModel = $null
if ($id -eq 'omniroute') {
    $omniBaseUrl = $baseBox.Text.Trim().TrimEnd('/')
    $omniModel = $modelBox.Text.Trim()
    if ($omniBaseUrl -notmatch '^https?://[^ ]+/v1$') {
        [Windows.Forms.MessageBox]::Show('Enter a valid HTTP(S) OmniRoute API base URL ending in /v1.', 'Invalid base URL') | Out-Null
        exit 2
    }
    if (!$omniModel) {
        [Windows.Forms.MessageBox]::Show('Enter a model ID. Use auto for OmniRoute automatic routing.', 'Model required') | Out-Null
        exit 2
    }
}

try {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    if ($r.Checked) {
        $sec = ConvertTo-SecureString $plain -AsPlainText -Force
        ConvertFrom-SecureString $sec | Set-Content $keyFile -Encoding ASCII
        Set-Content $providerFile $id -Encoding ASCII
        if ($id -eq 'omniroute') {
            Set-Content $baseUrlFile $omniBaseUrl -Encoding UTF8
            Set-Content $modelFile $omniModel -Encoding UTF8
        } else {
            Remove-Item $baseUrlFile, $modelFile -Force -ErrorAction SilentlyContinue
        }
    } else {
        Remove-Item $keyFile, $providerFile, $baseUrlFile, $modelFile -Force -ErrorAction SilentlyContinue
    }

    [Environment]::SetEnvironmentVariable($envName, $plain, 'Process')
    $k.Clear()
    $f.Dispose()

    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'scripts\Prepare-Bundled-OpenClaw.ps1')
    if ($LASTEXITCODE -ne 0) {
        throw 'OpenClaw build or prerequisite setup failed. Check the source-build log under LocalAppData.'
    }

    if ($id -eq 'omniroute') {
        # OpenClaw's custom-provider onboarding reads CUSTOM_API_KEY from the process
        # environment and stores it in its credential profile. The secret is not passed
        # as a command-line argument.
        $env:CUSTOM_API_KEY = $plain
        $onboardArgs = @(
            'onboard', '--non-interactive', '--accept-risk', '--skip-health',
            '--mode', 'local',
            '--auth-choice', 'custom-api-key',
            '--custom-base-url', $omniBaseUrl,
            '--custom-provider-id', 'omniroute',
            '--custom-compatibility', 'openai',
            '--custom-model-id', $omniModel
        )
        $openclawCommand = Get-Command 'openclaw' -ErrorAction SilentlyContinue
        if ($openclawCommand) {
            & $openclawCommand.Source @onboardArgs
        } else {
            $entry = Join-Path $root 'openclaw-main\openclaw.mjs'
            if (!(Test-Path $entry)) { throw 'Could not find the OpenClaw CLI after setup.' }
            & node $entry @onboardArgs
        }
        if ($LASTEXITCODE -ne 0) {
            throw 'OmniRoute provider setup failed. Check the OpenClaw onboarding output.'
        }
        Remove-Item Env:CUSTOM_API_KEY -ErrorAction SilentlyContinue
    }

    $plain = $null
    & powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'scripts\OpenClaw-Full.ps1') -RunGateway
    exit $LASTEXITCODE
} catch {
    Remove-Item Env:CUSTOM_API_KEY -ErrorAction SilentlyContinue
    [Windows.Forms.MessageBox]::Show($_.Exception.Message, 'OpenClaw Quick Start failed') | Out-Null
    exit 1
}

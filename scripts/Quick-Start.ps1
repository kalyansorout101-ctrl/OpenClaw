Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$ErrorActionPreference='Stop'
$root=Split-Path -Parent (Split-Path -Parent $PSCommandPath)
$dir=Join-Path $env:LOCALAPPDATA 'OpenClaw-Full-NightShift\credentials'
$keyFile=Join-Path $dir 'provider-key.dpapi'
$providerFile=Join-Path $dir 'provider.txt'
$f=New-Object Windows.Forms.Form
$f.Text='OpenClaw NightShift - Quick Start';$f.StartPosition='CenterScreen';$f.Size='520,340';$f.FormBorderStyle='FixedDialog';$f.MaximizeBox=$false;$f.TopMost=$true
function AddLabel($text,$x,$y,$w,$h,$size=9){$l=New-Object Windows.Forms.Label;$l.Text=$text;$l.Location=New-Object Drawing.Point($x,$y);$l.Size=New-Object Drawing.Size($w,$h);$l.Font=New-Object Drawing.Font('Segoe UI',$size);$f.Controls.Add($l)}
AddLabel 'Connect your AI provider' 24 20 450 34 16
AddLabel 'Choose who issued your key, paste it below, then click Start OpenClaw.' 26 58 455 38
AddLabel 'AI provider' 27 108 120 22
$c=New-Object Windows.Forms.ComboBox;$c.DropDownStyle='DropDownList';[void]$c.Items.AddRange([object[]]@('Google Gemini','Groq','OpenRouter','OpenAI','Anthropic'));$c.SelectedIndex=0;$c.Location=New-Object Drawing.Point(27,132);$c.Size=New-Object Drawing.Size(450,28);$f.Controls.Add($c)
AddLabel 'API key' 27 174 120 22
$k=New-Object Windows.Forms.TextBox;$k.Location=New-Object Drawing.Point(27,198);$k.Size=New-Object Drawing.Size(450,27);$k.UseSystemPasswordChar=$true;$f.Controls.Add($k)
$r=New-Object Windows.Forms.CheckBox;$r.Text='Remember this key encrypted for my Windows account';$r.Checked=$true;$r.Location=New-Object Drawing.Point(27,235);$r.Size=New-Object Drawing.Size(450,24);$f.Controls.Add($r)
$b=New-Object Windows.Forms.Button;$b.Text='Start OpenClaw';$b.Location=New-Object Drawing.Point(340,267);$b.Size=New-Object Drawing.Size(137,34);$b.DialogResult='OK';$f.AcceptButton=$b;$f.Controls.Add($b)
$x=New-Object Windows.Forms.Button;$x.Text='Cancel';$x.Location=New-Object Drawing.Point(245,267);$x.Size=New-Object Drawing.Size(85,34);$x.DialogResult='Cancel';$f.CancelButton=$x;$f.Controls.Add($x)
if((Test-Path $keyFile)-and(Test-Path $providerFile)){try{$p=(Get-Content $providerFile -Raw).Trim();$names=@{google='Google Gemini';groq='Groq';openrouter='OpenRouter';openai='OpenAI';anthropic='Anthropic'};if($names.ContainsKey($p)){$c.SelectedItem=$names[$p];$sec=ConvertTo-SecureString (Get-Content $keyFile -Raw).Trim();$ptr=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec);try{$k.Text=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)}finally{[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)}}}catch{$k.Clear()}}
if($f.ShowDialog() -ne [Windows.Forms.DialogResult]::OK){exit 0}
$plain=$k.Text.Trim();if(!$plain){[Windows.Forms.MessageBox]::Show('Paste your API key before starting.','API key required')|Out-Null;exit 2}
$id=switch($c.SelectedItem.ToString()){'Google Gemini'{'google'}'Groq'{'groq'}'OpenRouter'{'openrouter'}'OpenAI'{'openai'}'Anthropic'{'anthropic'}}
$envName=switch($id){google{'GEMINI_API_KEY'}groq{'GROQ_API_KEY'}openrouter{'OPENROUTER_API_KEY'}openai{'OPENAI_API_KEY'}anthropic{'ANTHROPIC_API_KEY'}}
try{New-Item -ItemType Directory -Path $dir -Force|Out-Null;if($r.Checked){$sec=ConvertTo-SecureString $plain -AsPlainText -Force;ConvertFrom-SecureString $sec|Set-Content $keyFile -Encoding ASCII;Set-Content $providerFile $id -Encoding ASCII}else{Remove-Item $keyFile,$providerFile -Force -ErrorAction SilentlyContinue}
[Environment]::SetEnvironmentVariable($envName,$plain,'Process');$plain=$null;$k.Clear();$f.Dispose()
& powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'scripts\Prepare-Bundled-OpenClaw.ps1')
if($LASTEXITCODE -ne 0){throw 'OpenClaw build or prerequisite setup failed. Check the source-build log under LocalAppData.'}
& powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'scripts\OpenClaw-Full.ps1') -RunGateway
exit $LASTEXITCODE
}catch{[Windows.Forms.MessageBox]::Show($_.Exception.Message,'OpenClaw Quick Start failed')|Out-Null;exit 1}

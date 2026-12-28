Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = "DirectStorage & GPU Streaming Booster v3.0 (GitHub Edition)"
$form.Size = New-Object System.Drawing.Size(580, 560)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(24, 24, 30)
$form.ForeColor = [System.Drawing.Color]::White

$title = New-Object System.Windows.Forms.Label
$title.Text = "DIRECTSTORAGE & BYPASS-IO OPTIMIZER v3.0"
$title.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(118, 185, 0)
$title.Location = New-Object System.Drawing.Point(20, 15)
$title.AutoSize = $true
$form.Controls.Add($title)

$outputBox = New-Object System.Windows.Forms.TextBox
$outputBox.Multiline = $true
$outputBox.ScrollBars = "Vertical"
$outputBox.ReadOnly = $true
$outputBox.BackColor = [System.Drawing.Color]::FromArgb(15, 15, 20)
$outputBox.ForeColor = [System.Drawing.Color]::LightGreen
$outputBox.Font = New-Object System.Drawing.Font("Consolas", 9.5)
$outputBox.Location = New-Object System.Drawing.Point(20, 285)
$outputBox.Size = New-Object System.Drawing.Size(520, 215)
$form.Controls.Add($outputBox)

function Log-Msg($msg) { $outputBox.AppendText("$msg`r`n") }

function Select-GameFolder($desc) {
    $d = New-Object System.Windows.Forms.FolderBrowserDialog
    $d.Description = $desc
    if ($d.ShowDialog() -eq "OK") { return $d.SelectedPath }
    return $null
}

$btn1 = New-Object System.Windows.Forms.Button
$btn1.Text = "1. Verifica Sistemul (BypassIO + GPU)"
$btn1.Location = New-Object System.Drawing.Point(20, 55)
$btn1.Size = New-Object System.Drawing.Size(250, 45)
$btn1.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 58)
$btn1.FlatStyle = "Flat"
$btn1.Add_Click({
    $outputBox.Clear()
    Log-Msg "=== VERIFICARE SISTEM DIRECTSTORAGE ==="
    $sysDrive = $env:SystemDrive
    $bypass = fsutil bypassIo state $sysDrive 2>&1
    if ($bypass -match "currently supported") {
        Log-Msg "[OK] BypassIO este ACTIV pe $sysDrive (NVMe -> VRAM direct)"
    } else {
        Log-Msg "[ATENTIE] BypassIO nu este activ pe $sysDrive."
    }
    $gpu = (Get-CimInstance Win32_VideoController).Name -join ", "
    Log-Msg "[GPU] Placa video: $gpu"
})
$form.Controls.Add($btn1)

$btn2 = New-Object System.Windows.Forms.Button
$btn2.Text = "2. Scaneaza Jocurile Instalate"
$btn2.Location = New-Object System.Drawing.Point(290, 55)
$btn2.Size = New-Object System.Drawing.Size(250, 45)
$btn2.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 58)
$btn2.FlatStyle = "Flat"
$btn2.Add_Click({
    $outputBox.Clear()
    Log-Msg "=== SCANARE JOCURI DIRECTSTORAGE ==="
    Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -gt 0 } | ForEach-Object {
        Log-Msg "Scanez $($_.Root)..."
        Get-ChildItem -Path $_.Root -Filter "dstorage.dll" -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
            $hasCore = Test-Path (Join-Path $_.DirectoryName "dstoragecore.dll")
            Log-Msg " -> $($_.DirectoryName) | v$($_.VersionInfo.ProductVersion) | GPU Decomp: $hasCore"
        }
    }
    Log-Msg "Scanare completa!"
})
$form.Controls.Add($btn2)

$btn3 = New-Object System.Windows.Forms.Button
$btn3.Text = "3. Turbo Streaming UE5 (Joc + AppData Auto)"
$btn3.Location = New-Object System.Drawing.Point(20, 110)
$btn3.Size = New-Object System.Drawing.Size(520, 45)
$btn3.BackColor = [System.Drawing.Color]::FromArgb(118, 185, 0)
$btn3.ForeColor = [System.Drawing.Color]::Black
$btn3.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$btn3.FlatStyle = "Flat"
$btn3.Add_Click({
    $outputBox.Clear()
    $folder = Select-GameFolder "Selecteaza folderul jocului UE5 (ex: Dune - Awakening sau ARK)"
    if (-not $folder) { Log-Msg "Anulat."; return }
    
    $tweak = @"

; === DirectStorage & NVMe Turbo Streaming v3.0 ===
[SystemSettings]
r.IO.MaxAsyncReadRequests=256
r.IO.UseDirectStorage=1
s.AsyncLoadingThreadEnabled=1
s.LevelStreamingComponentsRegistrationGranularity=10
r.Streaming.PoolSize=8192
r.Streaming.MaxTempMemoryAllowed=1024
"@
    $inis = Get-ChildItem -Path $folder -Filter "Engine.ini" -Recurse -ErrorAction SilentlyContinue
    if ($inis.Count -gt 0) {
        foreach ($i in $inis) {
            if (-not (Test-Path "$($i.FullName).bak")) { Copy-Item $i.FullName "$($i.FullName).bak" -Force }
            Add-Content $i.FullName $tweak
            Log-Msg "[OK] Aplicat in folder joc: $($i.FullName)"
        }
    } else {
        $cfg = Join-Path $folder "Saved\Config\Windows"
        New-Item -ItemType Directory -Path $cfg -Force | Out-Null
        $newIni = Join-Path $cfg "Engine.ini"
        Set-Content $newIni $tweak
        Log-Msg "[OK] Creat in folder joc: $newIni"
    }

    $appDataInis = Get-ChildItem -Path $env:LOCALAPPDATA -Filter "Engine.ini" -Recurse -ErrorAction SilentlyContinue | Where-Object { $_.FullName -match "Dune|Ark|ShooterGame|Unreal" }
    foreach ($ai in $appDataInis) {
        if (-not (Test-Path "$($ai.FullName).bak")) { Copy-Item $ai.FullName "$($ai.FullName).bak" -Force }
        Add-Content $ai.FullName $tweak
        Log-Msg "[OK] Aplicat automat si in AppData: $($ai.FullName)"
    }
})
$form.Controls.Add($btn3)

$btn4 = New-Object System.Windows.Forms.Button
$btn4.Text = "4. Upgrade DirectStorage la Ultima Versiune (Selecteaza Joc)"
$btn4.Location = New-Object System.Drawing.Point(20, 165)
$btn4.Size = New-Object System.Drawing.Size(520, 45)
$btn4.BackColor = [System.Drawing.Color]::FromArgb(0, 120, 215)
$btn4.ForeColor = [System.Drawing.Color]::White
$btn4.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$btn4.FlatStyle = "Flat"
$btn4.Add_Click({
    $outputBox.Clear()
    Log-Msg "Caut cea mai noua versiune dstorage.dll disponibila pe PC..."
    $bestDll = $null
    $bestVer = [Version]"0.0.0.0"
    Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -gt 0 } | ForEach-Object {
        Get-ChildItem -Path $_.Root -Filter "dstorage.dll" -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
            try {
                $v = [Version]($_.VersionInfo.ProductVersion -replace '[^0-9.]','')
                if ($v -gt $bestVer) { $bestVer = $v; $bestDll = $_ }
            } catch {}
        }
    }
    if (-not $bestDll) { Log-Msg "[EROARE] Nu s-a gasit niciun dstorage.dll sursa."; return }
    $src = $bestDll.DirectoryName
    Log-Msg "[SURSA GASITA] v$bestVer in: $src"
    
    $target = Select-GameFolder "Selecteaza folderul jocului de actualizat"
    if (-not $target) { Log-Msg "Anulat."; return }
    $found = Get-ChildItem -Path $target -Filter "dstorage.dll" -Recurse -ErrorAction SilentlyContinue
    if ($found.Count -eq 0) { Log-Msg "[INFO] Jocul selectat nu suporta DirectStorage nativ."; return }
    foreach ($f in $found) {
        $dir = $f.DirectoryName
        if (-not (Test-Path "$($f.FullName).bak")) { Copy-Item $f.FullName "$($f.FullName).bak" -Force }
        Copy-Item (Join-Path $src "dstorage.dll") $dir -Force
        if (Test-Path (Join-Path $src "dstoragecore.dll")) {
            $tCore = Join-Path $dir "dstoragecore.dll"
            if ((Test-Path $tCore) -and (-not (Test-Path "$tCore.bak"))) { Copy-Item $tCore "$tCore.bak" -Force }
            Copy-Item (Join-Path $src "dstoragecore.dll") $dir -Force
        }
        Log-Msg "[UPGRADAT la v$bestVer] $dir"
    }
})
$form.Controls.Add($btn4)

$btn5 = New-Object System.Windows.Forms.Button
$btn5.Text = "5. Restore / Restabileste Fisierele Originale (.bak)"
$btn5.Location = New-Object System.Drawing.Point(20, 220)
$btn5.Size = New-Object System.Drawing.Size(520, 45)
$btn5.BackColor = [System.Drawing.Color]::FromArgb(180, 50, 50)
$btn5.ForeColor = [System.Drawing.Color]::White
$btn5.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$btn5.FlatStyle = "Flat"
$btn5.Add_Click({
    $outputBox.Clear()
    $target = Select-GameFolder "Selecteaza folderul jocului pentru restaurare backup (.bak)"
    if (-not $target) { Log-Msg "Anulat."; return }
    $baks = Get-ChildItem -Path $target -Filter "*.bak" -Recurse -ErrorAction SilentlyContinue
    if ($baks.Count -eq 0) { Log-Msg "[INFO] Nu am gasit fisiere .bak in acest folder."; return }
    foreach ($b in $baks) {
        $orig = $b.FullName -replace '\.bak$',''
        Move-Item -Path $b.FullName -Destination $orig -Force
        Log-Msg "[RESTAURAT] $orig"
    }
})
$form.Controls.Add($btn5)

[void]$form.ShowDialog()

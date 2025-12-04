Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$form = New-Object System.Windows.Forms.Form
$form.Text = "WiFi Signal Monitor"
$form.Size = New-Object System.Drawing.Size(450, 600)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.BackColor = [System.Drawing.Color]::FromArgb(240, 240, 245)

$signalHistory = New-Object System.Collections.Generic.List[int]
$maxHistoryPoints = 60

$panelTop = New-Object System.Windows.Forms.Panel
$panelTop.Location = New-Object System.Drawing.Point(0, 0)
$panelTop.Size = New-Object System.Drawing.Size(450, 80)
$panelTop.BackColor = [System.Drawing.Color]::FromArgb(70, 130, 180)
$form.Controls.Add($panelTop)

$labelSSID = New-Object System.Windows.Forms.Label
$labelSSID.Location = New-Object System.Drawing.Point(20, 15)
$labelSSID.Size = New-Object System.Drawing.Size(400, 25)
$labelSSID.Font = New-Object System.Drawing.Font("Arial", 14, [System.Drawing.FontStyle]::Bold)
$labelSSID.ForeColor = [System.Drawing.Color]::White
$labelSSID.Text = "Scanning..."
$panelTop.Controls.Add($labelSSID)

$labelInterface = New-Object System.Windows.Forms.Label
$labelInterface.Location = New-Object System.Drawing.Point(20, 45)
$labelInterface.Size = New-Object System.Drawing.Size(400, 20)
$labelInterface.Font = New-Object System.Drawing.Font("Arial", 9)
$labelInterface.ForeColor = [System.Drawing.Color]::FromArgb(220, 220, 220)
$labelInterface.Text = "Interface: Wi-Fi"
$panelTop.Controls.Add($labelInterface)

$labelSignal = New-Object System.Windows.Forms.Label
$labelSignal.Location = New-Object System.Drawing.Point(20, 100)
$labelSignal.Size = New-Object System.Drawing.Size(400, 60)
$labelSignal.Font = New-Object System.Drawing.Font("Arial", 42, [System.Drawing.FontStyle]::Bold)
$labelSignal.ForeColor = [System.Drawing.Color]::FromArgb(70, 130, 180)
$labelSignal.Text = "-- %"
$labelSignal.TextAlign = "MiddleCenter"
$form.Controls.Add($labelSignal)

$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Location = New-Object System.Drawing.Point(30, 170)
$progressBar.Size = New-Object System.Drawing.Size(380, 30)
$progressBar.Style = "Continuous"
$progressBar.Maximum = 100
$progressBar.Value = 0
$form.Controls.Add($progressBar)

$panelGraph = New-Object System.Windows.Forms.Panel
$panelGraph.Location = New-Object System.Drawing.Point(30, 220)
$panelGraph.Size = New-Object System.Drawing.Size(380, 120)
$panelGraph.BackColor = [System.Drawing.Color]::White
$panelGraph.BorderStyle = "FixedSingle"
$panelGraph.Add_Paint({
    param($sender, $e)
    $g = $e.Graphics
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    
    $width = $panelGraph.Width - 2
    $height = $panelGraph.Height - 2
    
    $gridPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(230, 230, 230), 1)
    for ($i = 0; $i -le 4; $i++) {
        $y = $height - ($i * $height / 4)
        $g.DrawLine($gridPen, 0, $y, $width, $y)
    }
    
    $font = New-Object System.Drawing.Font("Arial", 7)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Gray)
    $g.DrawString("100%", $font, $brush, 2, 2)
    $g.DrawString("50%", $font, $brush, 2, $height/2 - 8)
    $g.DrawString("0%", $font, $brush, 2, $height - 15)
    
    if ($signalHistory.Count -gt 1) {
        $points = New-Object System.Collections.Generic.List[System.Drawing.PointF]
        
        for ($i = 0; $i -lt $signalHistory.Count; $i++) {
            $x = ($i / $maxHistoryPoints) * $width
            $y = $height - (($signalHistory[$i] / 100.0) * $height)
            $points.Add([System.Drawing.PointF]::new($x, $y))
        }
        
        $linePen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(70, 130, 180), 2)
        $g.DrawLines($linePen, $points.ToArray())
        
        $fillBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
            [System.Drawing.Point]::new(0, 0),
            [System.Drawing.Point]::new(0, $height),
            [System.Drawing.Color]::FromArgb(100, 70, 130, 180),
            [System.Drawing.Color]::FromArgb(10, 70, 130, 180)
        )
        
        $fillPoints = New-Object System.Collections.Generic.List[System.Drawing.PointF]
        $fillPoints.AddRange($points)
        $fillPoints.Add([System.Drawing.PointF]::new($width, $height))
        $fillPoints.Add([System.Drawing.PointF]::new(0, $height))
        
        $g.FillPolygon($fillBrush, $fillPoints.ToArray())
    }
})
$form.Controls.Add($panelGraph)

$panelInfo = New-Object System.Windows.Forms.Panel
$panelInfo.Location = New-Object System.Drawing.Point(30, 355)
$panelInfo.Size = New-Object System.Drawing.Size(380, 100)
$panelInfo.BackColor = [System.Drawing.Color]::White
$panelInfo.BorderStyle = "FixedSingle"
$form.Controls.Add($panelInfo)

$labelRSSI = New-Object System.Windows.Forms.Label
$labelRSSI.Location = New-Object System.Drawing.Point(15, 10)
$labelRSSI.Size = New-Object System.Drawing.Size(350, 25)
$labelRSSI.Font = New-Object System.Drawing.Font("Arial", 11)
$labelRSSI.Text = "RSSI: -- dBm"
$panelInfo.Controls.Add($labelRSSI)

$labelSpeed = New-Object System.Windows.Forms.Label
$labelSpeed.Location = New-Object System.Drawing.Point(15, 40)
$labelSpeed.Size = New-Object System.Drawing.Size(350, 25)
$labelSpeed.Font = New-Object System.Drawing.Font("Arial", 11)
$labelSpeed.Text = "Speed: -- Mbps"
$panelInfo.Controls.Add($labelSpeed)

$labelChannel = New-Object System.Windows.Forms.Label
$labelChannel.Location = New-Object System.Drawing.Point(15, 70)
$labelChannel.Size = New-Object System.Drawing.Size(350, 25)
$labelChannel.Font = New-Object System.Drawing.Font("Arial", 11)
$labelChannel.Text = "Channel: --"
$panelInfo.Controls.Add($labelChannel)

$panelAvailable = New-Object System.Windows.Forms.Panel
$panelAvailable.Location = New-Object System.Drawing.Point(30, 470)
$panelAvailable.Size = New-Object System.Drawing.Size(380, 50)
$panelAvailable.BackColor = [System.Drawing.Color]::FromArgb(245, 245, 250)
$panelAvailable.BorderStyle = "FixedSingle"
$form.Controls.Add($panelAvailable)

$labelAvailTitle = New-Object System.Windows.Forms.Label
$labelAvailTitle.Location = New-Object System.Drawing.Point(15, 5)
$labelAvailTitle.Size = New-Object System.Drawing.Size(350, 20)
$labelAvailTitle.Font = New-Object System.Drawing.Font("Arial", 9, [System.Drawing.FontStyle]::Bold)
$labelAvailTitle.Text = "Available Signals:"
$panelAvailable.Controls.Add($labelAvailTitle)

$labelAvailable = New-Object System.Windows.Forms.Label
$labelAvailable.Location = New-Object System.Drawing.Point(15, 25)
$labelAvailable.Size = New-Object System.Drawing.Size(350, 20)
$labelAvailable.Font = New-Object System.Drawing.Font("Arial", 10)
$labelAvailable.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
$labelAvailable.Text = "Scanning..."
$panelAvailable.Controls.Add($labelAvailable)

$labelStatus = New-Object System.Windows.Forms.Label
$labelStatus.Location = New-Object System.Drawing.Point(30, 530)
$labelStatus.Size = New-Object System.Drawing.Size(380, 20)
$labelStatus.Font = New-Object System.Drawing.Font("Arial", 8)
$labelStatus.ForeColor = [System.Drawing.Color]::Gray
$labelStatus.Text = "Last update: --"
$labelStatus.TextAlign = "MiddleCenter"
$form.Controls.Add($labelStatus)

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 2000

$timer.Add_Tick({
    try {
        $raw = netsh wlan show interfaces
        $text = $raw | Out-String
        
        $currentSSID = ""
        if ($text -match 'SSID\s+:\s+([^\r\n]+)') {
            $currentSSID = $matches[1].Trim()
            $labelSSID.Text = $currentSSID
        }
        
        $currentSignal = 0
        if ($text -match '(\d+)\s*%') {
            $currentSignal = [int]$matches[1]
            $labelSignal.Text = "$currentSignal %"
            $progressBar.Value = $currentSignal
            
            $signalHistory.Add($currentSignal)
            if ($signalHistory.Count -gt $maxHistoryPoints) {
                $signalHistory.RemoveAt(0)
            }
            $panelGraph.Invalidate()
            
            if ($currentSignal -ge 70) {
                $labelSignal.ForeColor = [System.Drawing.Color]::Green
            } elseif ($currentSignal -ge 50) {
                $labelSignal.ForeColor = [System.Drawing.Color]::Orange
            } else {
                $labelSignal.ForeColor = [System.Drawing.Color]::Red
            }
        }
        
        if ($text -match 'Rssi\s+:\s+(-?\d+)') {
            $labelRSSI.Text = "RSSI: $($matches[1]) dBm"
        }
        
        if ($text -match 'Mbps\)\s+:\s+([\d.]+)') {
            $labelSpeed.Text = "Speed: $($matches[1]) Mbps"
        }
        
        $allLines = $text -split "`n"
        foreach ($l in $allLines) {
            if ($l -match ':\s*(\d+)\s*$' -and $l -notmatch 'Mbps|%|GUID') {
                $labelChannel.Text = "Channel: $($matches[1])"
                break
            }
        }
        
        if ($currentSSID -ne "") {
            $networks = netsh wlan show networks mode=bssid
            $signals = @()
            $inCurrentSSID = $false
            
            foreach ($line in $networks) {
                if ($line -match "SSID \d+ : $([regex]::Escape($currentSSID))") {
                    $inCurrentSSID = $true
                } elseif ($line -match 'SSID \d+ :') {
                    $inCurrentSSID = $false
                }
                
                if ($inCurrentSSID -and $line -match '(\d+)\s*%') {
                    $sig = [int]$matches[1]
                    $signals += $sig
                }
            }
            
            if ($signals.Count -gt 0) {
                $maxSignal = ($signals | Measure-Object -Maximum).Maximum
                $minSignal = ($signals | Measure-Object -Minimum).Minimum
                $avgSignal = [math]::Round(($signals | Measure-Object -Average).Average)
                
                if ($signals.Count -eq 1) {
                    $labelAvailable.Text = "1 AP detected"
                } else {
                    $labelAvailable.Text = "$($signals.Count) APs: Max $maxSignal%, Min $minSignal%, Avg $avgSignal%"
                }
                
                if ($maxSignal -gt $currentSignal) {
                    $labelAvailable.ForeColor = [System.Drawing.Color]::Green
                } else {
                    $labelAvailable.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
                }
            } else {
                $labelAvailable.Text = "No APs detected"
                $labelAvailable.ForeColor = [System.Drawing.Color]::FromArgb(100, 100, 100)
            }
        }
        
        $labelStatus.Text = "Updated: " + (Get-Date -Format "HH:mm:ss")
        
    } catch {
        $labelStatus.Text = $_.Exception.Message.Substring(0, [Math]::Min(50, $_.Exception.Message.Length))
    }
})

$timer.Start()

$form.Add_FormClosing({
    $timer.Stop()
    $timer.Dispose()
})

[void]$form.ShowDialog()

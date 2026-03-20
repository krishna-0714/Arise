Add-Type -AssemblyName System.Drawing

function New-RoundedRectPath {
  param([float]$X, [float]$Y, [float]$W, [float]$H, [float]$R)
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = [Math]::Min($R * 2, [Math]::Min($W, $H))
  $rect = New-Object System.Drawing.RectangleF($X, $Y, $d, $d)
  $path.AddArc($rect, 180, 90)
  $rect.X = $X + $W - $d
  $path.AddArc($rect, 270, 90)
  $rect.Y = $Y + $H - $d
  $path.AddArc($rect, 0, 90)
  $rect.X = $X
  $path.AddArc($rect, 90, 90)
  $path.CloseFigure()
  return $path
}

function Draw-Box {
  param(
    [System.Drawing.Graphics]$G,
    [float]$X, [float]$Y, [float]$W, [float]$H, [float]$R,
    [System.Drawing.Color]$Fill, [System.Drawing.Color]$Border,
    [bool]$Shadow = $false
  )
  if ($Shadow) {
    $sp = New-RoundedRectPath ($X + 3) ($Y + 4) $W $H $R
    $sb = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(35, 16, 40, 64))
    $G.FillPath($sb, $sp)
    $sb.Dispose()
    $sp.Dispose()
  }
  $p = New-RoundedRectPath $X $Y $W $H $R
  $b = New-Object System.Drawing.SolidBrush $Fill
  $pen = New-Object System.Drawing.Pen ($Border, 2)
  $G.FillPath($b, $p)
  $G.DrawPath($pen, $p)
  $b.Dispose()
  $pen.Dispose()
  $p.Dispose()
}

function Draw-Text {
  param(
    [System.Drawing.Graphics]$G,
    [string]$Text,
    [System.Drawing.Font]$Font,
    [System.Drawing.Color]$Color,
    [float]$X, [float]$Y, [float]$W, [float]$H,
    [System.Drawing.StringAlignment]$Align = [System.Drawing.StringAlignment]::Near
  )
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = $Align
  $sf.LineAlignment = [System.Drawing.StringAlignment]::Near
  $sf.Trimming = [System.Drawing.StringTrimming]::EllipsisWord
  $br = New-Object System.Drawing.SolidBrush $Color
  $rf = New-Object System.Drawing.RectangleF($X, $Y, $W, $H)
  $G.DrawString($Text, $Font, $br, $rf, $sf)
  $br.Dispose()
  $sf.Dispose()
}

function New-ArrowPen {
  param([System.Drawing.Color]$Color, [float]$Width, [bool]$Dashed = $false)
  $pen = New-Object System.Drawing.Pen ($Color, $Width)
  $cap = New-Object System.Drawing.Drawing2D.AdjustableArrowCap(6, 8, $true)
  $pen.CustomEndCap = $cap
  $pen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
  $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  if ($Dashed) {
    $pen.DashStyle = [System.Drawing.Drawing2D.DashStyle]::Dash
    $pen.DashPattern = @(6, 4)
  }
  return $pen
}

$w = 2200
$h = 1300
$bmp = New-Object System.Drawing.Bitmap $w, $h
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit

$bgRect = New-Object System.Drawing.Rectangle 0, 0, $w, $h
$bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush $bgRect, ([System.Drawing.ColorTranslator]::FromHtml("#f7fbff")), ([System.Drawing.ColorTranslator]::FromHtml("#edf4fb")), 30
$g.FillRectangle($bgBrush, $bgRect)
$bgBrush.Dispose()

$titleFont = New-Object System.Drawing.Font "Segoe UI", 30, ([System.Drawing.FontStyle]::Bold)
$subFont = New-Object System.Drawing.Font "Segoe UI", 14, ([System.Drawing.FontStyle]::Regular)
$sectionFont = New-Object System.Drawing.Font "Segoe UI", 22, ([System.Drawing.FontStyle]::Bold)
$cardFont = New-Object System.Drawing.Font "Segoe UI", 15, ([System.Drawing.FontStyle]::Bold)
$bodyFont = New-Object System.Drawing.Font "Segoe UI", 12, ([System.Drawing.FontStyle]::Regular)
$monoFont = New-Object System.Drawing.Font "Consolas", 11, ([System.Drawing.FontStyle]::Bold)
$flowFont = New-Object System.Drawing.Font "Segoe UI", 10, ([System.Drawing.FontStyle]::Bold)

Draw-Box -G $g -X 24 -Y 20 -W 2152 -H 84 -R 16 -Fill ([System.Drawing.ColorTranslator]::FromHtml("#0f4e83")) -Border ([System.Drawing.ColorTranslator]::FromHtml("#0a3a61")) -Shadow $true
Draw-Text -G $g -Text "AutiConnect Architecture - Clean System View" -Font $titleFont -Color ([System.Drawing.Color]::White) -X 52 -Y 34 -W 1300 -H 48
Draw-Text -G $g -Text "Mobile App + FastAPI AI Service + Supabase" -Font $subFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#d6eaf9")) -X 1500 -Y 60 -W 650 -H 24 -Align ([System.Drawing.StringAlignment]::Far)

$colY = 140
$colH = 1120
$leftX = 40; $leftW = 680
$midX = 760; $midW = 680
$rightX = 1480; $rightW = 680

Draw-Box -G $g -X $leftX -Y $colY -W $leftW -H $colH -R 20 -Fill ([System.Drawing.ColorTranslator]::FromHtml("#f4f9ff")) -Border ([System.Drawing.ColorTranslator]::FromHtml("#a7c5e2")) -Shadow $true
Draw-Box -G $g -X $midX -Y $colY -W $midW -H $colH -R 20 -Fill ([System.Drawing.ColorTranslator]::FromHtml("#f6fbff")) -Border ([System.Drawing.ColorTranslator]::FromHtml("#a7c5e2")) -Shadow $true
Draw-Box -G $g -X $rightX -Y $colY -W $rightW -H $colH -R 20 -Fill ([System.Drawing.ColorTranslator]::FromHtml("#f4faf8")) -Border ([System.Drawing.ColorTranslator]::FromHtml("#a6ceb8")) -Shadow $true

Draw-Text -G $g -Text "Mobile App (Flutter)" -Font $sectionFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#143f61")) -X 70 -Y 178 -W 620 -H 34
Draw-Text -G $g -Text "Backend AI Service (FastAPI)" -Font $sectionFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#143f61")) -X 790 -Y 178 -W 620 -H 34
Draw-Text -G $g -Text "Supabase Cloud" -Font $sectionFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1b4a36")) -X 1510 -Y 178 -W 620 -H 34

Draw-Box -G $g -X 70 -Y 230 -W 620 -H 110 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c8dced"))
Draw-Text -G $g -Text "UI Layer" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#163e5d")) -X 90 -Y 255 -W 200 -H 24
Draw-Text -G $g -Text "BoardScreen (AAC grid + status)" -Font $monoFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f4158")) -X 90 -Y 282 -W 500 -H 22

Draw-Box -G $g -X 70 -Y 360 -W 620 -H 130 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c8dced"))
Draw-Text -G $g -Text "State Layer" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#163e5d")) -X 90 -Y 385 -W 200 -H 24
Draw-Text -G $g -Text "ContextProvider: 15s loop (scan -> analyze -> update symbols)" -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#284b64")) -X 90 -Y 412 -W 580 -H 40
Draw-Text -G $g -Text "States: scanning / analyzing / success / error / offline" -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#45617a")) -X 90 -Y 444 -W 580 -H 22

Draw-Box -G $g -X 70 -Y 510 -W 300 -H 180 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c8dced"))
Draw-Text -G $g -Text "ContextRepositoryImpl" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#163e5d")) -X 88 -Y 536 -W 260 -H 24
Draw-Text -G $g -Text "wifi_scan`nAiApiClient -> /process-context" -Font $monoFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f4158")) -X 88 -Y 566 -W 260 -H 90

Draw-Box -G $g -X 390 -Y 510 -W 300 -H 180 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c8dced"))
Draw-Text -G $g -Text "SymbolRepository + Sync" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#163e5d")) -X 408 -Y 536 -W 260 -H 24
Draw-Text -G $g -Text "symbol lookup by room`nqueue taps (offline_queue)`nsyncOnBoot + flushOfflineQueue" -Font $monoFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f4158")) -X 408 -Y 566 -W 260 -H 98

Draw-Box -G $g -X 70 -Y 710 -W 620 -H 220 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c8dced"))
Draw-Text -G $g -Text "Local Secure Storage" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#163e5d")) -X 90 -Y 736 -W 240 -H 24
Draw-Text -G $g -Text "SQLCipher DB with LocalDbCipher key (flutter_secure_storage)." -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#284b64")) -X 90 -Y 762 -W 560 -H 24
Draw-Text -G $g -Text "cached_symbols | cached_rooms | wifi_fingerprints | offline_queue" -Font $monoFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f4158")) -X 90 -Y 792 -W 560 -H 22

Draw-Box -G $g -X 790 -Y 230 -W 620 -H 130 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c8dced"))
Draw-Text -G $g -Text "API Gateway + Security Middleware" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#163e5d")) -X 810 -Y 255 -W 430 -H 24
Draw-Text -G $g -Text "CORS + security headers + pydantic validation" -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#284b64")) -X 810 -Y 282 -W 580 -H 22
Draw-Text -G $g -Text "get_current_user_id() verifies JWT with Supabase" -Font $monoFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f4158")) -X 810 -Y 308 -W 580 -H 22

Draw-Box -G $g -X 790 -Y 380 -W 620 -H 120 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c8dced"))
Draw-Text -G $g -Text "Routes" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#163e5d")) -X 810 -Y 404 -W 120 -H 24
Draw-Text -G $g -Text "/process-context | /train-model | /analyze-sentiment" -Font $monoFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f4158")) -X 810 -Y 432 -W 580 -H 22

Draw-Box -G $g -X 790 -Y 520 -W 620 -H 210 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c8dced"))
Draw-Text -G $g -Text "AI Core" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#163e5d")) -X 810 -Y 546 -W 120 -H 24
Draw-Text -G $g -Text "processor_cache (per-user AIProcessor)" -Font $monoFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f4158")) -X 810 -Y 574 -W 580 -H 22
Draw-Text -G $g -Text "KNN room inference + heuristic fallback + model train/persist" -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#284b64")) -X 810 -Y 602 -W 580 -H 40

Draw-Box -G $g -X 1510 -Y 230 -W 620 -H 110 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c6e1d4"))
Draw-Text -G $g -Text "Auth" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1b4a36")) -X 1530 -Y 255 -W 120 -H 24
Draw-Text -G $g -Text "JWT sessions for app + backend verification" -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#315945")) -X 1530 -Y 282 -W 560 -H 22

Draw-Box -G $g -X 1510 -Y 360 -W 620 -H 300 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c6e1d4"))
Draw-Text -G $g -Text "Postgres + RLS" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1b4a36")) -X 1530 -Y 386 -W 220 -H 24
Draw-Text -G $g -Text "rooms, symbols, messages, user_models" -Font $monoFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#2b4c3b")) -X 1530 -Y 414 -W 560 -H 22
Draw-Text -G $g -Text "Family-scoped access policies across core tables." -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#315945")) -X 1530 -Y 442 -W 560 -H 24

Draw-Box -G $g -X 1510 -Y 680 -W 620 -H 250 -R 12 -Fill ([System.Drawing.Color]::White) -Border ([System.Drawing.ColorTranslator]::FromHtml("#c6e1d4"))
Draw-Text -G $g -Text "What this enables" -Font $cardFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#1b4a36")) -X 1530 -Y 706 -W 220 -H 24
Draw-Text -G $g -Text "Fast context-aware UI updates, offline resilience," -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#315945")) -X 1530 -Y 734 -W 560 -H 24
Draw-Text -G $g -Text "and secure cloud consistency across devices." -Font $bodyFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#315945")) -X 1530 -Y 760 -W 560 -H 24

$penBlue = New-ArrowPen -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f5a93")) -Width 3.2
$penGreen = New-ArrowPen -Color ([System.Drawing.ColorTranslator]::FromHtml("#17885a")) -Width 3.2
$penOrange = New-ArrowPen -Color ([System.Drawing.ColorTranslator]::FromHtml("#c9781b")) -Width 3.2
$penGray = New-ArrowPen -Color ([System.Drawing.ColorTranslator]::FromHtml("#4b6278")) -Width 2.8
$penDash = New-ArrowPen -Color ([System.Drawing.ColorTranslator]::FromHtml("#1f5a93")) -Width 3.0 -Dashed $true

$g.DrawLine($penGray, 380, 490, 220, 510)
$g.DrawLine($penGray, 380, 490, 540, 510)
$g.DrawLine($penGray, 540, 690, 540, 710)

$g.DrawLine($penBlue, 370, 590, 790, 440)
Draw-Text -G $g -Text "F1 context inference" -Font $flowFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#103654")) -X 520 -Y 506 -W 170 -H 20

$g.DrawLine($penBlue, 790, 450, 390, 420)
Draw-Text -G $g -Text "F2 predicted room" -Font $flowFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#103654")) -X 560 -Y 408 -W 160 -H 20

$g.DrawLine($penDash, 1090, 300, 1510, 285)
Draw-Text -G $g -Text "F3 backend JWT verify" -Font $flowFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#103654")) -X 1170 -Y 272 -W 180 -H 20

$g.DrawLine($penDash, 690, 285, 1510, 285)
Draw-Text -G $g -Text "F4 app auth session" -Font $flowFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#103654")) -X 970 -Y 250 -W 160 -H 20

$g.DrawLine($penGreen, 1410, 610, 1700, 414)
Draw-Text -G $g -Text "F5 model read/write" -Font $flowFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#125a3e")) -X 1460 -Y 518 -W 170 -H 20

$g.DrawLine($penGreen, 690, 620, 1510, 420)
Draw-Text -G $g -Text "F6 boot sync rooms/symbols" -Font $flowFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#125a3e")) -X 1030 -Y 546 -W 220 -H 20

$g.DrawLine($penOrange, 190, 812, 1510, 438)
Draw-Text -G $g -Text "F7 offline_queue -> messages" -Font $flowFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#7c4a10")) -X 900 -Y 708 -W 220 -H 20

Draw-Box -G $g -X 1500 -Y 108 -W 640 -H 34 -R 8 -Fill ([System.Drawing.ColorTranslator]::FromHtml("#e7f3ec")) -Border ([System.Drawing.ColorTranslator]::FromHtml("#b9d8c7"))
Draw-Text -G $g -Text "Legend: blue=runtime API, green=sync/model persistence, orange=deferred queue flush" -Font $flowFont -Color ([System.Drawing.ColorTranslator]::FromHtml("#2e5744")) -X 1514 -Y 117 -W 620 -H 20

$outPath = Join-Path (Get-Location) "architecture_flow_diagram.png"
$bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)

$penBlue.Dispose()
$penGreen.Dispose()
$penOrange.Dispose()
$penGray.Dispose()
$penDash.Dispose()

$titleFont.Dispose()
$subFont.Dispose()
$sectionFont.Dispose()
$cardFont.Dispose()
$bodyFont.Dispose()
$monoFont.Dispose()
$flowFont.Dispose()

$g.Dispose()
$bmp.Dispose()

Write-Output "Generated $outPath"

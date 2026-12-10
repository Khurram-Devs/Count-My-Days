# Generates Stillliving's brand PNGs with GDI+.
# Usage: powershell -ExecutionPolicy Bypass -File tool/generate_brand_assets.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root 'assets\brand'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$paper = [System.Drawing.ColorTranslator]::FromHtml('#F6F0E5')
$ink = [System.Drawing.ColorTranslator]::FromHtml('#1C1A17')
$ember = [System.Drawing.ColorTranslator]::FromHtml('#A94B2F')
$darkPaper = [System.Drawing.ColorTranslator]::FromHtml('#12100E')
$darkInk = [System.Drawing.ColorTranslator]::FromHtml('#F3ECDF')
$darkEmber = [System.Drawing.ColorTranslator]::FromHtml('#E18962')

function New-BrandImage {
    param(
        [int]$Size,
        [System.Drawing.Color]$Background,
        [double]$MarkScale,
        [System.Drawing.Color]$InkColor,
        [System.Drawing.Color]$AccentColor,
        [string]$Path
    )
    $bitmap = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $graphics.Clear($Background)

        $scale = ($Size / 1024.0) * $MarkScale
        $cx = $Size / 2.0
        $cy = $Size / 2.0

        $inkPen = New-Object System.Drawing.Pen($InkColor, (58 * $scale))
        $inkPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $inkPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
        $accentPen = New-Object System.Drawing.Pen($AccentColor, (66 * $scale))
        $accentPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
        $accentPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
        try {
            foreach ($stem in @(332, 512, 692)) {
                $x = $cx + (($stem - 512) * $scale)
                $graphics.DrawLine(
                    $inkPen,
                    [float]$x,
                    [float]($cy - (242 * $scale)),
                    [float]$x,
                    [float]($cy + (188 * $scale))
                )
                $graphics.DrawLine(
                    $inkPen,
                    [float]$x,
                    [float]($cy + (188 * $scale)),
                    [float]($x + (104 * $scale)),
                    [float]($cy + (188 * $scale))
                )
            }
            $graphics.DrawLine(
                $accentPen,
                [float]($cx - (262 * $scale)),
                [float]($cy + (352 * $scale)),
                [float]($cx + (268 * $scale)),
                [float]($cy - (324 * $scale))
            )
        }
        finally {
            $inkPen.Dispose()
            $accentPen.Dispose()
        }
        $bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $graphics.Dispose()
        $bitmap.Dispose()
    }
    Write-Output "wrote $Path"
}

$transparent = [System.Drawing.Color]::Transparent

New-BrandImage -Size 1024 -Background $paper -MarkScale 0.82 -InkColor $ink -AccentColor $ember -Path (Join-Path $outDir 'app_icon.png')
New-BrandImage -Size 1024 -Background $transparent -MarkScale 0.60 -InkColor $ink -AccentColor $ember -Path (Join-Path $outDir 'app_icon_foreground.png')
New-BrandImage -Size 1024 -Background $transparent -MarkScale 0.60 -InkColor ([System.Drawing.Color]::Black) -AccentColor ([System.Drawing.Color]::Black) -Path (Join-Path $outDir 'app_icon_monochrome.png')
New-BrandImage -Size 1024 -Background $transparent -MarkScale 0.40 -InkColor $ink -AccentColor $ember -Path (Join-Path $outDir 'splash_light.png')
New-BrandImage -Size 1024 -Background $transparent -MarkScale 0.40 -InkColor $darkInk -AccentColor $darkEmber -Path (Join-Path $outDir 'splash_dark.png')
New-BrandImage -Size 1152 -Background $transparent -MarkScale 0.40 -InkColor $ink -AccentColor $ember -Path (Join-Path $outDir 'splash_android12.png')
New-BrandImage -Size 1152 -Background $transparent -MarkScale 0.40 -InkColor $darkInk -AccentColor $darkEmber -Path (Join-Path $outDir 'splash_android12_dark.png')

Write-Output 'Brand assets generated.'

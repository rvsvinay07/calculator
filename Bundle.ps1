$htmlPath = Join-Path $PSScriptRoot "index.html"
$cssPath = Join-Path $PSScriptRoot "index.css"
$calcJsPath = Join-Path $PSScriptRoot "calculator.js"
$appJsPath = Join-Path $PSScriptRoot "app.js"
$imgPath = Join-Path $PSScriptRoot "logo.png"
$outputPath = Join-Path $PSScriptRoot "alphanifty-calculator-single.html"

$html = Get-Content -Path $htmlPath -Raw -Encoding UTF8
$css = Get-Content -Path $cssPath -Raw -Encoding UTF8
$calcJs = Get-Content -Path $calcJsPath -Raw -Encoding UTF8
$appJs = Get-Content -Path $appJsPath -Raw -Encoding UTF8

# Embed logo in Base64 if it exists
if (Test-Path $imgPath) {
    $imgBytes = [System.IO.File]::ReadAllBytes($imgPath)
    $imgBase64 = [Convert]::ToBase64String($imgBytes)
    $imgDataUrl = "data:image/png;base64,$imgBase64"
    $css = $css -replace 'url\(''logo\.png''\)', "url('$imgDataUrl')"
    $css = $css -replace 'url\("logo\.png"\)', "url('$imgDataUrl')"
    $css = $css -replace 'url\(logo\.png\)', "url('$imgDataUrl')"
    $html = $html -replace 'src="logo\.png"', "src=`"$imgDataUrl`""
}

# Replace linked CSS with inline CSS
$html = $html -replace '<link rel="stylesheet" href="index\.css(?:\?v=\d+)?">', "<style>$css</style>"

# Replace linked JS with inline JS
$html = $html -replace '<script src="calculator\.js(?:\?v=\d+)?"></script>', "<script>`n$calcJs`n</script>"
$html = $html -replace '<script src="app\.js(?:\?v=\d+)?"></script>', "<script>`n$appJs`n</script>"

Set-Content -Path $outputPath -Value $html -Encoding UTF8
Write-Output "Successfully bundled premium calculator to: $outputPath"

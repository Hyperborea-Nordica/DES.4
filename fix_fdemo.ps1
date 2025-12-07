# Fix fdemo.c by removing EOF character (Ctrl+Z = 0x1A)
$content = Get-Content fdemo.c -Raw
$content = $content.TrimEnd([char]0x1A, [char]13, [char]10, [char]32, [char]9)
$content = $content + "`n"
Set-Content -Path fdemo_clean.c -Value $content -NoNewline
Write-Host "fdemo.c cleaned. Created fdemo_clean.c"


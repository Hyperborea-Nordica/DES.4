# Fix fastdes.c by removing EOF character (Ctrl+Z = 0x1A)
$content = Get-Content fastdes.c -Raw
$content = $content.TrimEnd([char]0x1A, [char]13, [char]10, [char]32, [char]9)
$content = $content + "`n"
Set-Content -Path fastdes_clean.c -Value $content -NoNewline
Write-Host "fastdes.c cleaned. Created fastdes_clean.c"


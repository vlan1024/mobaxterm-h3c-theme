# NOC Midnight - MobaXterm temasi
# MobaXterm KAPALIYKEN calistir:  powershell -ExecutionPolicy Bypass -File .\NOC-Midnight-uygula.ps1

$ini = "$env:APPDATA\MobaXterm\MobaXterm.ini"
$enc = [System.Text.Encoding]::Default

if (Get-Process | Where-Object { $_.ProcessName -like '*MobaXterm*' }) {
    Write-Warning "MobaXterm acik! Kapatip tekrar calistir (yoksa kapanirken ayarlarin uzerine yazar)."
}

$backup = "$ini.yedek_$(Get-Date -Format yyyyMMdd_HHmmss)"
Copy-Item $ini $backup
Write-Host "Yedek: $backup"

$fontName = 'Cascadia Mono'
$fontSize = 14
$fg     = '212,220,235'   # #D4DCEB
$bg     = '15,20,32'      # #0F1420
$cursor = '255,180,84'    # #FFB454

$palette = [ordered]@{
    Black='28,35,51';        BoldBlack='75,86,104'
    Red='242,109,120';       BoldRed='255,138,147'
    Green='127,217,154';     BoldGreen='159,240,181'
    Yellow='242,196,109';    BoldYellow='255,217,138'
    Blue='95,168,245';       BoldBlue='130,190,255'
    Magenta='199,146,234';   BoldMagenta='221,176,255'
    Cyan='79,214,208';       BoldCyan='122,234,228'
    White='184,194,214';     BoldWhite='242,245,250'
    ForegroundColour=$fg;    BackgroundColour=$bg;   CursorColour=$cursor
}

$text = [System.IO.File]::ReadAllText($ini, $enc)

# 1) Global renk paleti
foreach ($k in $palette.Keys) {
    $text = [regex]::Replace($text, "(?m)^$k=.*$", "$k=$($palette[$k])")
}

# 2) Global font
$text = [regex]::Replace($text, '(?m)^Font2=.*$', "Font2=$fontName")
$text = [regex]::Replace($text, '(?m)^FontHeight2=.*$', "FontHeight2=$fontSize")

# 3) Kayitli tum oturumlar: font + on plan/arka plan/imlec
$text = [regex]::Replace($text,
    '#[^%#\r\n]+%\d+%0%0%-1%15%\d+,\d+,\d+%\d+,\d+,\d+%\d+,\d+,\d+%',
    "#$fontName%$fontSize%0%0%-1%15%$fg%$bg%$cursor%")

# 4) Temayi Settings > Terminal > Colors listesine ekle
$hex = ($palette.Values | ForEach-Object { ($_ -split ',' | ForEach-Object { '{0:X2}' -f [int]$_ }) -join '' }) -join ','
$line = "NOC Midnight=$hex"
if ($text -match '(?m)^NOC Midnight=') {
    $text = [regex]::Replace($text, '(?m)^NOC Midnight=.*$', $line)
} else {
    $text = $text -replace '(\[ColorThemes\]\r?\n)', "`$1$line`r`n"
}

[System.IO.File]::WriteAllText($ini, $text, $enc)
Write-Host "NOC Midnight uygulandi. MobaXterm'i acabilirsin."

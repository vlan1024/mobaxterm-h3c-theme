# H3C Comware syntax highlighting - MobaXterm
# MobaXterm KAPALIYKEN calistir:
#   powershell -ExecutionPolicy Bypass -File .\H3C-Syntax-uygula.ps1

param([int]$Syntax = 101)

$ini = "$env:APPDATA\MobaXterm\MobaXterm.ini"
$enc = [System.Text.Encoding]::Default

# Renk gruplari (NOC Midnight paletinden gelir)
$underline = ''
# KIRMIZI: down / hata / bloklu
$red = "[^A-Za-z0-9_-](DOWN|Down|ADM|down|shutdown|Unselected|DISCARDING|Discarding|BLOCKING|BLOCKED|Blocked|Disabled|disabled|disable|deny|Denied|denied|Failed|failed|failure|Fail|fail|errors|error|Error|ERROR|Inactive|unreachable|Timeout|timeout|Offline|Unauthenticated|Absent|Not ready|Rejected|Reject|Expired|Invalid|Abnormal|Fault|(Incomplete|Unrecognized|Ambiguous|Wrong|Too many)[a-z ]+ found at '.' position.)[^A-Za-z0-9_-]"
# YESIL: up / calisiyor
$green = "[^A-Za-z0-9_-](UP|Up|Selected|FORWARDING|Forwarding|forwarding|Established|ESTABLISHED|Full|FULL|permit|Enabled|enabled|enable|Active|active|successfully|success|Success|Connected|connected|Normal|normal|Master|Online|Authenticated|Running|Run|Ready|Valid)[^A-Za-z0-9_-]"
# SARI: IP adresleri (/prefix) ve H3C MAC formatı (xxxx-xxxx-xxxx)
$h = '[0-9a-fA-F]'
# Not: MobaXterm eslesmenin ilk ve son karakterini boyamaz -> her kalip iki yandan birer sinir karakteri alir
$yellow = "[^0-9A-Za-z._:-]([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(/[0-9]+)?|$h$h$h$h-$h$h$h$h-$h$h$h$h)[^0-9A-Za-z_:-]"
# MAVI: interface isimleri
$blue = "[^A-Za-z0-9_-]((Ten-|ten-|Twenty-Five|twenty-five|Forty|forty|Hundred|hundred|M-|m-)?(GigabitEthernet|gigabitethernet)[0-9/:.]*|(Ten-|ten-|Twenty-Five|twenty-five|Forty|forty|Hundred|hundred)?(GigE|gige)[0-9/:.]*|Atm[0-9/:.]+|Dialer[0-9]+|Vsi-interface[0-9]+|WLAN-(Radio|BSS|ESS)[0-9/:]+|Virtual-Template[0-9]+|M-GE[0-9/]+|Ethernet[0-9/]+|(XGE|FGE|HGE|WGE|MGE|GE)[0-9]+/[0-9/:.]+|(Bridge|Route)-Aggregation[0-9.]+|(BAGG|RAGG)[0-9.]+|Vlan-interface[0-9]+|Vlanif[0-9]+|Vlan[0-9]+|(LoopBack|InLoop|Loop|NULL|Tunnel|REG)[0-9]+)[^A-Za-z0-9/:._-]"
# MOR: config + CLI komutlari (masaustu loglarindan en sik kullanilanlar)
$kw = (@(
  # CLI / islem komutlari
  'display','disp','dis','system-view','sys','quit','qu','return','save force','save','reboot slot','reboot','ping','tracert',
  'terminal monitor','terminal logging','terminal debugging','debugging','reset','copy','dir','cd','delete','boot-loader file','boot-loader',
  'current-configuration','curr','cur','this','brief','inter','int','version','ver','logbuffer','verbose',
  # interface / port
  'interface range','interface','description','port link-type','port link-mode','port link-aggregation group','port trunk permit vlan',
  'port trunk pvid vlan','port trunk','port hybrid pvid vlan','port hybrid vlan','port hybrid','port access vlan','port access','port group',
  'port-security','port-isolate','link-aggregation mode','link-aggregation lacp','link-aggregation','loopback-detection','mad',
  'broadcast-suppression','multicast-suppression','unicast-suppression','poe-profile','poe','mac-vlan','voice-vlan','dialer-group','pvc','map bridge',
  # L2 / L3
  'ip address','ip route-static','ipv6 address','vlan','undo','stp','lldp','irf-port-configuration','irf-port','irf-optimize','irf','arp','mac-address','dhcp',
  # AAA / 802.1X / guvenlik
  'dot1x','mac-authentication','local-user','role name','user-role','authorization-attribute','domain','radius scheme','hwtacacs scheme',
  'authentication-mode','service-type','password','ssl','ssh server','ssh user','acl','rule',
  # WLAN
  'wlan ap','wlan','service-template','radio','serial-id','ap-model',
  # yonetim
  'snmp-agent','ntp-service','info-center','line vty','line class','line','user-interface','clock','mirroring-group','qos'
) -join '|')
# Yan yana komutlar (undo port ..., dis interface ...) tek eslesme olsun diye tekrar eden grup
$magenta = "[^A-Za-z0-9_-](($kw)( ($kw))*)[^A-Za-z0-9_-]"
# CYAN: prompt <SW> [SW] [SW-GigabitEthernet1/0/1] ve sysname
# Prompt'ta < > [ ] sinir gorevi gorur (isim boyanir, parantezler beyaz kalir)
$cyan = "([<\[][A-Za-z0-9_][A-Za-z0-9_./:-]*[]>]|[^A-Za-z0-9_-]sysname [A-Za-z0-9_.-]+[^A-Za-z0-9_.-])"
$blink = ''

$block = @"
[CustomSyntax1]
Name=H3C Comware
UseRegex=1
Def1=$underline
Def2=$red
Def3=$green
Def4=$yellow
Def5=$blue
Def6=$magenta
Def7=$cyan
Def8=$blink
CaseSensitive=1

"@

if (Get-Process | Where-Object { $_.ProcessName -like '*MobaXterm*' }) {
    Write-Warning "MobaXterm acik gorunuyor! Kapatip tekrar calistir."
}

$backup = "$ini.yedek_$(Get-Date -Format yyyyMMdd_HHmmss)"
Copy-Item $ini $backup
Write-Host "Yedek: $backup"

$text = [System.IO.File]::ReadAllText($ini, $enc)

# CustomSyntax1 bolumunu degistir (yoksa ekle)
if ($text -match '(?ms)^\[CustomSyntax1\]\r?\n.*?(?=^\[)') {
    $text = [regex]::Replace($text, '(?ms)^\[CustomSyntax1\]\r?\n.*?(?=^\[)', { param($m) $block -replace "`r?`n", "`r`n" })
} else {
    $text = $text.TrimEnd() + "`r`n`r`n" + ($block -replace "`r?`n", "`r`n")
}

# Syntax listesi: 0 None, 1 Standard, 2 Unix shell, 3 Cisco, 4 Perl, 5 SQL,
# Ozel syntax'lar 100'den baslar: 101 = CustomSyntax1 (H3C Comware)  [MobaXterm'in kendisi 101 yazdi]
$syn = $Syntax
$text = [regex]::Replace($text, '(?m)^SyntaxType=.*$', "SyntaxType=$syn")
# Tum kayitli oturumlarda syntax alanini degistir
$text = [regex]::Replace($text, '(_Std_Colors_0_%\d+%\d+%\d+%)\d+%', "`${1}$syn%")

[System.IO.File]::WriteAllText($ini, $text, $enc)
Write-Host "H3C Comware syntax uygulandi."

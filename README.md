# MobaXterm: NOC Midnight teması + H3C Comware syntax highlighting

Ağ cihazlarıyla (özellikle H3C Comware switch/AC) çalışırken MobaXterm terminalini daha okunur hâle getiren iki PowerShell script'i.

## İçerik

| Dosya | Ne yapar |
|---|---|
| `NOC-Midnight-uygula.ps1` | Koyu lacivert **NOC Midnight** renk teması, Cascadia Mono fontu. Tüm kayıtlı oturumlara uygular ve Settings → Terminal → Colors listesine ekler. |
| `H3C-Syntax-uygula.ps1` | **H3C Comware** özel syntax highlighting tanımı. Tüm kayıtlı oturumlara uygular. |

## Renkler

| Renk | Boyanan |
|---|---|
| Cyan | Switch adı / prompt (`<SW>`, `[SW]`, `[SW-GigabitEthernet1/0/1]`), `sysname` |
| Mavi | Interface isimleri (`GE1/0/1`, `XGE`, `Ten-GigabitEthernet`, `Bridge-Aggregation`, `Vlan-interface`, `LoopBack` …) |
| Sarı | IP adresleri (`/prefix` dahil) ve H3C MAC formatı (`xxxx-xxxx-xxxx`) |
| Yeşil | `UP`, `Selected`, `Online`, `Authenticated`, `enable`, `Success` … |
| Kırmızı | `DOWN`, `ADM`, `shutdown`, `Offline`, `Failed`, `% Incomplete command …` … |
| Mor | Komutlar ve config anahtar kelimeleri (`dis int brief`, `undo port trunk permit vlan`, `dot1x`, `wlan ap` …) |

## Kurulum

1. MobaXterm'i **tamamen kapatın** (tepsi simgesi dahil). MobaXterm kapanırken ayarları `MobaXterm.ini` dosyasına yazar ve açıkken yapılan değişikliklerin üzerine yazar.
2. Script'leri çalıştırın:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\NOC-Midnight-uygula.ps1
   powershell -ExecutionPolicy Bypass -File .\H3C-Syntax-uygula.ps1
   ```
3. MobaXterm'i açın ve oturuma bağlanın.

Script'ler `%APPDATA%\MobaXterm\MobaXterm.ini` dosyasını düzenler ve her çalıştırmada aynı klasöre zaman damgalı bir yedek (`MobaXterm.ini.yedek_YYYYMMDD_HHMMSS`) alır. Geri dönmek için yedeği `MobaXterm.ini` adıyla geri koymanız yeterli.

> Portable MobaXterm kullanıyorsanız `MobaXterm.ini` exe'nin yanındadır. Script'teki `$ini` yolunu ona göre değiştirin.

## Özelleştirme

- **Font / boyut:** `NOC-Midnight-uygula.ps1` içindeki `$fontName`, `$fontSize`.
- **Yeni komut/kelime eklemek:** `H3C-Syntax-uygula.ps1` içindeki `$kw` listesine (mor) ya da `$red` / `$green` kalıplarına ekleyin.
- **Syntax numarası:** MobaXterm özel syntax'ları 100'den numaralar (`CustomSyntax1` = `101`). Farklıysa `-Syntax <numara>` parametresini verin.

## MobaXterm regex motorunun özellikleri (öğrenilenler)

MobaXterm'in syntax motoru standart regex'ten farklı davranıyor:

- **Eşleşmenin ilk ve son karakteri boyanmaz.** Bu yüzden her kalıp iki yandan birer sınır karakteri alır, örneğin `[^A-Za-z0-9_-](kelime)[^A-Za-z0-9_-]`.
- **Metin akış hâlinde boyanır.** Sonda sınır karakteri yoksa `disabled` kelimesi ekrana `disable` geldiği anda yarım boyanır.
- **Karakter sınıfında `\]` desteklenmiyor.** Bunun yerine `]` sınıfın ilk karakteri olarak yazılmalı: `[]>]`.
- **Aynı renkteki iki eşleşme aradaki boşluğu paylaşamaz.** Yan yana komutlar tekrar eden bir grupla tek eşleşme yapılır: `((kw)( (kw))*)`.

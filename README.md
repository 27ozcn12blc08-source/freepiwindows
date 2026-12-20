# Freepi Desktop for Windows

Freepi coding agent'ini Windows masaüstü uygulaması olarak çalıştıran bağımsız bir
port. Resmi depo (`github.com/dennisonbertram/freepi-desktop`) yalnızca imzalı
**macOS** derlemeleri yayınlıyor; Windows derlemesi yok. Bu klasör, macOS
uygulamasının kabuğunu (Electron penceresi + araç çubuğu + oturum kontrolleri)
açık kaynak `free-pi-cli` üzerinde yeniden kurar.

```
Pencere (xterm.js)  <->  Electron main  <->  ConPTY (node-pty)  <->  free-pi-cli (pi TUI)
```

## Hızlı başlangıç

1. `launcher.bat` dosyasına çift tıklayın.
2. İlk çalıştırmada bağımlılıklar kurulur (npm + Electron runtime, ~1 dakika).
3. Uygulama açılır; agent terminali otomatik başlar.
4. İlk açılışta Freepi sözleşmesi ve giriş ekranı gelir (GitHub ile giriş önerilir).

İsteğe bağlı: `make-shortcut.bat` masaüstüne **Freepi Desktop** kısayolu ve ikonu
ekler.

## Gereksinimler

- Windows 10 (1809+) veya Windows 11, x64 ya da Arm64
- **Node.js 22.15 veya üzeri** — yoksa `launcher.bat` winget ile kurmaya çalışır
- İnternet (npm paketleri ve Freepi API'si için)
- İsteğe bağlı: Git for Windows (agent kabuk komutlarını Git Bash'te çalıştırır)

## Dosyalar

| Dosya | Görev |
| --- | --- |
| `launcher.bat` | Ana giriş noktası: Node/bağımlılık kontrolü, preflight, uygulamayı başlatır |
| `make-shortcut.bat` | Masaüstüne ikonlu kısayol oluşturur |
| `update.bat` | `free-pi-cli` ve diğer paketleri günceller |
| `app/main.js` | Electron ana süreç: pencere, ConPTY, IPC |
| `app/preload.js` | Renderer'a açılan dar API köprüsü |
| `app/renderer/` | Arayüz: başlık çubuğu, araç çubuğu, xterm.js terminali, durum çubuğu |
| `app/preflight.js` | Başlatma öncesi sağlık kontrolü (launcher.bat çağırır) |
| `app/diag-pty.js` | Tanılama: agent'ı ham ConPTY üzerinde çalıştırıp çıktıyı döker |
| `app/icon.ico` | Uygulama ve kısayol ikonu |
| `data/state.json` | Son proje klasörü ve pencere boyutu |
| `Belgeler\Freepi Desktop\sessions.json` | Oturum arşivi: oturum listesi + başlatma kayıtları |
| `logs/` | `app.log`, npm/Electron kurulum logları |
| `workspace/` | Varsayılan proje klasörü (ilk açılışta) |

## Arayüz

- **Oturumlar** — üstteki açılır panel: kayıtlı oturumların **adı, saati, klasörü ve
  mesaj sayısı** listelenir. Satıra tıklayınca o oturum `free-pi-cli --session <id>`
  ile aynı klasörde yeniden açılır (sohbet geçmişine geri dönülür).
- **Klasor** — proje klasörünü seçer, agent'ı yeni klasörde yeniden başlatır
- **Yeni Oturum** — `free-pi-cli --new`
- **Devam Et** — `free-pi-cli --continue`
- **Yeniden Baslat** — aynı argümanlarla agent'ı yeniden başlatır
- **Durdur** — agent'ı kapatır, terminal size kalır
- **Prompt ver (jailbreak)** — `AGENTS.md dosyasını seçin` diyalogu açar; seçilen dosya
  agent veri klasörüne kopyalanır: `C:\Users\<kullanici>\.free-pi\agent\<dosya>`
  (kullanıcı adı sabit kodlanmaz, otomatiik çözülür). Sonuç durum çubuğunda yazar.

### Oturum kaydı (Belgeler)

Oturum listesi her açılışta taranır ve **Belgeler** klasörüne yazılır:

```
C:\Users\<kullanici>\Belgeler\Freepi Desktop\sessions.json
```

Dosya üç şey tutar: o anki oturum listesi (ad, başlangıç, son katılım, klasör, mesaj
sayısı, dosya yolu), uygulamanın başlattığı oturumların kaydı (tarih, klasör, argüman)
ve agent veri klasörü. Panelin altında bu dosyanın yolu görünür.

Oturumların kendisi free-pi-cli tarafından şurada tutulur:

```
C:\Users\<kullanici>\.free-pi\agent\sessions\--<klasor-yolu>--\<zaman>_<id>.jsonl
```

Durum çubuğu: agent durumu, terminal boyutu (`154x41` gibi), aktif klasör,
`free-pi-cli` sürümü, agent Node yolu. Agent'ın sağ altta yazdığı `credits`
yazısı bu kabukta **`froeiys`** olarak gösterilir.

Klavye: `Ctrl+V` yapıştırır, seçim yapınca kopyalar, `F5` yeniler,
`Ctrl+Shift+I` devtools açar.

Komut satırı argümanları agent'a aktarılır:

```
launcher.bat --continue     son oturumu sürdürerek aç
launcher.bat --new          yeni oturumla aç
```

## Sorun giderme

- **Uygulama açılmıyor / hata penceresi** → `logs\app.log` dosyasına bakın.
- **Bağımlılık hatası** → `logs\npm-install.log` ve `logs\electron-install.log`.
- **Electron runtime eksik** → `node node_modules\electron\install.js`
  (npm'in `allowScripts` politikası Electron'un postinstall'ını atlayabilir;
  `launcher.bat` bunu zaten elle yapar).
- **Preflight başarısız** → çıktıdaki `[FAIL]` satırı sorunu söyler. Genel çözüm:
  `node_modules` klasörünü silip `launcher.bat`'ı yeniden çalıştırmak.
- **PowerShell "running scripts is disabled"** → bu port `npx.ps1` kullanmaz;
  yerel `node.exe` ile çalışır. Yine de görürseniz:
  `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`
- **Agent kilitli kaldı / eski süreç kaldıysa** → Görev Yöneticisi'nden
  `free-pi-cli` içeren `node.exe` süreçlerini bitirin, uygulamayı yeniden açın.
- **Sıfırlama** → `data\state.json` ve `logs\` silinebilir; giriş bilgileri
  `~\.free-pi\agent` içinde durur (silinirse yeniden giriş gerekir).

## Tanılama kancaları (test amaçlı)

| Ortam değişkeni | Etki |
| --- | --- |
| `FREPI_NODE_EXE` | Agent'ın kullanacağı `node.exe` yolu (launcher.bat doldurur) |
| `FREPI_AGENT_ARGS` | Varsayılan agent argümanları |
| `FREPI_CAPTURE_MS=8000,17000` | Belirtilen milisaniyelerde sayfa görüntüsü alır (`logs/capture-N.png`) |
| `FREPI_TEST_KEYS=metin` | 6 saniye sonra renderer üzerinden tuş gönderir (uçtan uca girdi testi) |
| `FREPI_OPEN_SESSIONS_MS=24000` | Belirtilen zamanda Oturumlar panelini açar |
| `FREPI_TEST_SESSION=0` | Panel açıldıktan 5 sn sonra 0. satıra tıklar (oturum devam testi) |
| `FREPI_TEST_AGENTS_MD=<yol>` | 3 sn sonra o dosyayı agent klasörüne kopyalar (AGENTS.md testi) |

## Kaldırma

Klasörü silmeniz yeterli. Masaüstü kısayolu varsa onu da silin. Giriş bilgileri
`~\.free-pi` içinde durur.

## Lisans ve atıf

- Agent: `free-pi-cli` (MIT) — github.com/dennisonbertram/free-pi-cli
- Terminal: xterm.js (MIT)
- Pseudo-terminal: node-pty (MIT)
- Kabuk: Electron (MIT)
- Freepi markası ve hizmeti: freepi.ai

SAYAÇ ROTA DEFTERİ — MVP

Neler var?
- Excel (.xlsx/.xls), CSV ve TXT dosyası içe aktarma
- Kolon eşleştirme: adres, mahalle, sayaç numarası, enlem, boylam
- Aynı tarihteki farklı dosyaları birleştirerek tek haritada gösterme
- Günlük çalışma başlangıç/bitiş saatleri
- Adres bazında ziyaret saati ve durum kaydı
- Takvim, dosya arama, elle adres ekleme
- PIN ile uygulama kilidi; 5 dakika işlem yapılmazsa otomatik kilitleme
- IndexedDB içindeki kayıtları AES-256-GCM ile cihazda şifreli saklama
- Şifreli yedek dışa aktarma ve PIN ile geri yükleme
- Aynı tarayıcıda son 10 şifreli yerel geri dönüş noktası
- Uygulama dosyalarını, Excel ve Leaflet kitaplıklarını servis çalışanıyla önbelleğe alma

KURULUM (ücretsiz statik yayın)
1) ZIP içeriğini bir klasöre çıkar.
2) GitHub'da yeni bir repository oluştur. Kodun herkese açık olacağını unutma; bu klasöre gerçek müşteri adresi/verisi koyma.
3) Bu klasördeki dört dosyayı (index.html, manifest.webmanifest, icon.svg, sw.js) repository'nin ana dizinine yükle.
4) Repository > Settings > Pages > Build and deployment bölümünde Deploy from a branch seç; branch olarak main ve /(root) seçip kaydet.
5) GitHub Pages'in verdiği HTTPS bağlantısını Android telefonda Chrome ile aç.
6) Chrome menüsünden “Ana ekrana ekle” veya “Uygulamayı yükle” seçeneğini kullan.
7) Uygulamayı ilk kez çevrimiçiyken aç; servis çalışanı uygulamayı ve Excel/harita kitaplıklarını önbelleğe alır. Adres listesi, ziyaret kaydı ve takvim temel işlemleri daha sonra çevrimdışı çalışabilir. Harita karoları ve adreslerden konum arama internet gerektirir.

ÖNEMLİ VERİ GÜVENLİĞİ
- Bu MVP verileri tarayıcıdaki IndexedDB içinde, o cihazda ve o tarayıcıda tutar. Hesapla giriş / bulut eşitleme yoktur.
- İlk açılışta en az 8 rakamlı bir PIN belirle. Bu PIN aynı cihazdaki dosya ve adres kayıtlarını şifreler; 5 dakika işlem yapılmazsa uygulama kilitlenir.
- PIN unutulursa yerel şifreli kayıtları açmak mümkün değildir. PIN’i güvenli sakla ve Kayıtlar bölümünden düzenli olarak şifreli yedek indir.
- Otomatik yerel yedekler yalnızca aynı tarayıcı/cihazda geri dönüş sağlar; telefon arızasına veya tarayıcı verisinin silinmesine karşı koruma değildir. Dışa aktarılan şifreli yedeği ayrı yerde sakla.
- Tarayıcı verisini silmek veya cihazı değiştirmek yerel kayıtları kaybettirebilir. Yeni cihazda yedek dosyasını PIN’inle geri yükle.
- Uygulamanın kodu GitHub Pages'te herkese açık olabilir; iş dosyalarını veya müşteri verilerini GitHub'a yükleme.
- Adreslerden konum bul özelliği, seçili adresteki mahalle/adres metnini OpenStreetMap Nominatim servisine gönderir. Kurum izni yoksa kullanma. Dosyanda enlem-boylam sütunu bulunması daha güvenlidir.
- Aksa Gaz'ın resmi uygulaması değildir. İşverenin bilgi güvenliği, KVKK, saha ve veri saklama kuralları onaylanmadan gerçek müşteri verisi kullanma.

GELİŞTİRME NOTU
Bu uygulama güvenlik incelemesinden geçmiş veya kurumsal onaylı bir sistem değildir. İstemci tarafı PIN/şifreleme, cihaz kaybı, zararlı yazılım, ekran görüntüsü, tarayıcı açık oturumu veya barındırma/CDN tedarik zinciri risklerini ortadan kaldırmaz. Uygulama, tarayıcı kökeni (GitHub Pages URL'si) değişmeden güncellendiğinde IndexedDB verisi aynı tarayıcıda kalır. Büyük sürüm değişikliklerinden önce mutlaka yedek al. Birden fazla cihaz arasında senkronizasyon istenirse yetkilendirme, erişim kontrolü, şifreleme ve kurumsal onay içeren ayrı bir sunucu tasarımı gerekir.

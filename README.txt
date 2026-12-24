SAYAÇ ROTA DEFTERİ — MVP

Neler var?
- Excel (.xlsx/.xls), CSV ve TXT dosyası içe aktarma
- Kolon eşleştirme: adres, mahalle, sayaç numarası, enlem, boylam
- Aynı tarihteki farklı dosyaları birleştirerek tek haritada gösterme
- Günlük çalışma başlangıç/bitiş saatleri
- Adres bazında ziyaret saati ve durum kaydı
- Takvim, dosya arama, elle adres ekleme
- JSON yedekleme ve geri yükleme
- Verileri sunucuya otomatik göndermeyen cihaz içi IndexedDB saklama

KURULUM (ücretsiz statik yayın)
1) ZIP içeriğini bir klasöre çıkar.
2) GitHub'da yeni bir repository oluştur. Kodun herkese açık olacağını unutma; bu klasöre gerçek müşteri adresi/verisi koyma.
3) Bu klasördeki dört dosyayı (index.html, manifest.webmanifest, icon.svg, sw.js) repository'nin ana dizinine yükle.
4) Repository > Settings > Pages > Build and deployment bölümünde Deploy from a branch seç; branch olarak main ve /(root) seçip kaydet.
5) GitHub Pages'in verdiği HTTPS bağlantısını Android telefonda Chrome ile aç.
6) Chrome menüsünden “Ana ekrana ekle” veya “Uygulamayı yükle” seçeneğini kullan.
7) İlk kullanımda internet gerekir. Excel okuma ve harita için CDN kütüphaneleri, harita katmanı ve gerektiğinde konum arama internet kullanır.

ÖNEMLİ VERİ GÜVENLİĞİ
- Bu MVP verileri tarayıcıdaki IndexedDB içinde, o cihazda ve o tarayıcıda tutar. Hesapla giriş / bulut eşitleme yoktur.
- Düzenli olarak Kayıtlar > Yedeği indir üzerinden JSON yedeği al. Tarayıcı verisini silmek veya cihazı değiştirmek yerel kayıtları kaybettirebilir.
- Uygulamanın kodu GitHub Pages'te herkese açık olabilir; iş dosyalarını veya müşteri verilerini GitHub'a yükleme.
- Adreslerden konum bul özelliği, seçili adresteki mahalle/adres metnini OpenStreetMap Nominatim servisine gönderir. Kurum izni yoksa kullanma. Dosyanda enlem-boylam sütunu bulunması daha güvenlidir.
- Aksa Gaz'ın resmi uygulaması değildir. İşverenin bilgi güvenliği, KVKK, saha ve veri saklama kuralları onaylanmadan gerçek müşteri verisi kullanma.

GELİŞTİRME NOTU
Uygulama, tarayıcı kökeni (GitHub Pages URL'si) değişmeden güncellendiğinde IndexedDB verisi aynı tarayıcıda kalır. Büyük sürüm değişikliklerinden önce mutlaka yedek al. Birden fazla cihaz arasında senkronizasyon istenirse yetkilendirme, erişim kontrolü, şifreleme ve kurumsal onay içeren ayrı bir sunucu tasarımı gerekir.

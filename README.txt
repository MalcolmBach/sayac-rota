ROTA DEFTERİ — ÇOK KULLANICILI SÜRÜM

UYGULAMA ÖZELLİKLERİ
- Kullanıcı adı ve şifreyle giriş; Gmail adresi ile doğrulama ve şifre kurtarma
- Beni hatırla seçeneği
- Her kullanıcıya ait kişisel profil ve isteğe bağlı çevrimiçi görünürlük
- Kullanıcıya özel adres listesi ve harita verileri
- Adresin seçilen çalışanla açıkça paylaşılması; paylaşılan adrese ortak not ekleme
- Fotoğraftan tarayıcı içinde OCR metin tanıma ve adres satırı önerileri
- Excel / CSV içe aktarma ve manuel adres ekleme
- Adrese fotoğraflı not ekleme
- Birebir ekip mesajlaşması
- Harita: uygulama içi OpenStreetMap; navigasyon Google Maps veya Yandex Maps'te açılabilir
- Çalışma başlangıç ve bitiş saati

GÜVENLİK TASARIMI
- Kullanıcı kimlik doğrulaması Supabase Auth üzerinden yapılır.
- Adres, dosya, not, fotoğraf, mesaj ve çalışma saati erişimi veritabanı RLS politikalarıyla korunur.
- Bir kullanıcı varsayılan olarak yalnızca kendi adreslerini görür. Adres sahibi açıkça paylaşırsa seçilen çalışan o adresi ve notlarını görebilir.
- Admin rolü veritabanında tanımlıdır; admin tüm kayıtları okuyabilir. Admin ekranı bu aşamada eklenmemiştir.
- Kurtarma e-postası ve hesap özel bilgileri herkese açık profil tablosunda tutulmaz.
- Service role anahtarı kesinlikle tarayıcıya veya GitHub'a eklenmemelidir.

KURULUM
1. Supabase'de ücretsiz bir proje oluştur.
2. Supabase Dashboard > SQL Editor bölümünde supabase/schema.sql dosyasının tamamını çalıştır.
3. Supabase Dashboard > Edge Functions bölümünde username-login adlı function oluştur. Kodunu supabase/functions/username-login/index.ts dosyasından al. Function için JWT verification kapalı olmalıdır; bu endpoint, kullanıcı adıyla oturum açma köprüsüdür ve parolayı Supabase Auth doğrular.
4. Function secrets içinde SUPABASE_URL, SUPABASE_ANON_KEY ve SUPABASE_SERVICE_ROLE_KEY değişkenlerinin bulunduğunu doğrula. Supabase'in otomatik sağladığı değerler yoksa Project Settings > API ekranından yalnızca Function secrets alanına ekle. Service role key'i asla istemci tarafına koyma.
5. Authentication > SMTP Settings bölümüne özel SMTP sağlayıcısı ekle. Supabase'in varsayılan e-posta hizmeti yalnızca proje ekibi adreslerine gönderir ve saatte 2 e-posta ile sınırlıdır; çalışanların Gmail doğrulama ve kurtarma e-postaları için özel SMTP gerekir.
6. Authentication > URL Configuration bölümünde Site URL olarak https://malcolmbach.github.io/sayac-rota/ ve Redirect URLs listesine aynı adresi ekle.
7. supabase-config.js dosyasını aç. url alanına Project URL, publishableKey alanına Publishable (anon) key değerini yaz. Service role key kullanma.
8. Değişikliği GitHub'a commit et. Uygulama https://malcolmbach.github.io/sayac-rota/ adresinde yayınlanır.
9. İlk kullanıcı hesabını oluştur ve Gmail doğrulama bağlantısını aç. Sonra kullanıcı adı ve şifrenle giriş yap.
10. Admin belirlemek için hesabın oluşturulduktan sonra SQL Editor'da aşağıdaki sorguda kullanıcı adını değiştirip çalıştır:
   update public.profiles set role = 'admin' where username = 'KULLANICI_ADI';

FOTOĞRAF TANIMA
Fotoğraflardaki yazılar tarayıcıda Tesseract OCR ile okunur; uygun görünen satırlar adres adayı olarak listelenir. Bu sürüm harici üretken yapay zekâya fotoğraf göndermez. El yazısı ve düşük kaliteli görüntülerde sonuçlar kontrol edilmelidir. Üretken yapay zekâ ile adres doğrulama daha sonra, API erişimi ve maliyeti netleştirilerek eklenebilir.

HARİTA
Uygulama içi harita OpenStreetMap katmanını kullanır. Google Maps ve Yandex Maps seçenekleri navigasyon bağlantısı olarak açılır. Google'ın yerleşik Maps JavaScript API'si API anahtarı ve faturalandırma yapılandırması gerektirir; bu nedenle ilk sürümde ücretli anahtar zorunlu kılınmamıştır.

SINIRLAR
- Supabase Free planında veritabanı ve dosya depolama kotası sınırlıdır; ücretsiz projeler bir hafta etkinlik olmazsa duraklatılabilir. Ücretsiz planda otomatik veritabanı yedekleri bulunmaz. Önemli kullanım için ayrıca yedekleme planı gereklidir.
- Bu uygulama bağımsız bir ekip çalışma aracıdır. Gerçek kişi adresleri, fotoğraflar ve mesajlar işlenmeden önce geçerli veri koruma yükümlülükleri ve kullanıcıların bilgilendirilmesi dikkate alınmalıdır.
- Şifreler uygulama veritabanında düz metin tutulmaz; Supabase Auth tarafından doğrulanır.
- Admin ekranı daha sonraki aşamada geliştirilecektir.

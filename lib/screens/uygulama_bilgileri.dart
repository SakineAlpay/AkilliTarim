import 'package:material_ui/material_ui.dart';

import '../utils/renkler.dart';

const uygulamaSurumu = '1.0.0';
const _yesil = UygulamaRenkleri.anaRenk;
const _sorular = [
  (
    'Nasıl tarla eklerim?',
    'Alt menüden Tarlalarım bölümünü açın. Tarla ekleme seçeneğine dokunun. Tarlanın adını, konumunu ve alanını girip kaydedin.',
  ),
  (
    'Mahsul önerisi nasıl oluşturulur?',
    'Ana sayfada Yeni analiz yap seçeneğine dokunun. Toprak ve iklim değerlerini ekrandaki birimlere göre girin. Model, benzer koşullardaki kayıtları kullanarak mahsulleri sıralar.',
  ),
  (
    'Hava durumunda ilçemi nasıl seçerim?',
    'Hava Durumu ekranında Manuel seçeneğine dokunun. Önce ili, ardından ilçeyi seçin. Hava Durumunu Getir düğmesine basın. Kayıtlı bir tarla için Tarlalarım seçeneğini kullanın.',
  ),
  (
    'Sulama planı neden oluşmadı?',
    'Su açığı sulama eşiğine ulaşmadığında veya düşük sıcaklık uyarısı olduğunda otomatik plan oluşturulmayabilir. Sonuç kartındaki açıklamayı kontrol edin. Toprak nemi alanına hava nemini girmeyin.',
  ),
  (
    'Toprak Besinleri için hangi değerleri girmeliyim?',
    'Laboratuvar raporunda toplam azotu yüzde, Olsen fosforunu ve değişebilir potasyumu mg/kg olarak kontrol edin. Mahsul önerisindeki N, P ve K sayılarını doğrudan kopyalamayın.',
  ),
  (
    'Takvime nasıl görev eklerim?',
    'Takvim sekmesinde günü seçin ve Görev ekle düğmesine dokunun. Görevi bitirdiğinizde yanındaki kutuyu işaretleyin.',
  ),
  (
    'Gelir ve giderleri tarlaya göre nasıl görürüm?',
    'Gelir ve Gider ekranında yılı ve ayı seçin. Tarla listesinden istediğiniz tarlayı seçerek işlemleri ve net bakiyeyi görüntüleyin.',
  ),
  (
    'Mühendise nasıl soru gönderirim?',
    'Mühendise danış bölümünde Yeni talep seçeneğini açın. Mühendisi seçip başlığı ve sorunuzu yazın. Yanıtı aynı talebin ayrıntılarında görebilirsiniz.',
  ),
  (
    'Paylaştığım analizi kim görebilir?',
    'Analiz paylaş seçeneği isteğe bağlıdır. Seçtiğiniz mühendis talebi kabul ettikten sonra eklediğiniz analizin ölçümlerini görebilir. Bekleyen talebi ayrıntı ekranından iptal edebilirsiniz.',
  ),
  (
    'Bildirimlerimi nerede bulabilirim?',
    'Ana sayfadaki zil simgesine dokunun. Bildirimler kapalıysa Ayarlar bölümünden Bildirim Ayarları ekranını açın. Danışmanlık bildirimleri uygulama içinde gösterilir.',
  ),
  (
    'Ekran yanıt vermiyorsa ne yapmalıyım?',
    'Önce bağlantınızı kontrol edin. Uygulama yanıt vermiyorsa kapatıp yeniden açın. Aynı kaydı tekrar göndermeden önce listeyi yenileyin. Sorun tekrarlanırsa ekran adını, saati ve son işlemi not edin.',
  ),
];
String _ara(String s) => s
    .replaceAll('İ', 'i')
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('ğ', 'g')
    .replaceAll('ü', 'u')
    .replaceAll('ö', 'o')
    .replaceAll('ş', 's')
    .replaceAll('ç', 'c')
    .trim();

class YardimEkrani extends StatefulWidget {
  const YardimEkrani({super.key});
  @override
  State<YardimEkrani> createState() => _YardimState();
}

class _YardimState extends State<YardimEkrani> {
  final alan = TextEditingController();
  @override
  void dispose() {
    alan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _ara(alan.text);
    final sonuc = _sorular
        .where((s) => _ara('${s.$1} ${s.$2}').contains(q))
        .toList();
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      appBar: AppBar(title: const Text('Yardım ve Destek')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            TextField(
              controller: alan,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Konu ara',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                suffixIcon: alan.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Aramayı temizle',
                        onPressed: () => setState(alan.clear),
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                q.isEmpty
                    ? 'Sık sorulan sorular'
                    : 'Sonuçlar (${sonuc.length})',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: _yesil,
                ),
              ),
            ),
            if (sonuc.isEmpty)
              const Text(
                'Sonuç bulunamadı. “Sulama” veya “analiz” gibi bir kelime deneyin.',
              ),
            for (final s in sonuc)
              Card(
                key: ValueKey(s.$1),
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  shape: const Border(),
                  textColor: _yesil,
                  iconColor: _yesil,
                  title: Text(
                    s.$1,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [Text(s.$2, style: const TextStyle(height: 1.5))],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class HakkindaEkrani extends StatelessWidget {
  const HakkindaEkrani({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UygulamaRenkleri.arkaPlan,
    appBar: AppBar(title: const Text('Hakkında')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            decoration: BoxDecoration(
              color: _yesil,
              borderRadius: BorderRadius.circular(22),
            ),
            padding: const EdgeInsets.all(24),
            child: const Column(
              children: [
                Icon(Icons.eco, size: 48, color: Colors.white),
                SizedBox(height: 8),
                Text(
                  'Akıllı Tarım',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Sürüm $uygulamaSurumu',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Akıllı Tarım ile tarlalarınızı, günlük işlerinizi ve harcamalarınızı takip edebilir, toprak analizlerinizi bir ziraat mühendisiyle paylaşabilirsiniz.',
            style: TextStyle(height: 1.55, fontSize: 16),
          ),
          const SizedBox(height: 18),
          const Card(
            color: Colors.white,
            elevation: 0,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Önerileri nasıl yorumlamalıyım?',
                    style: TextStyle(
                      color: _yesil,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Mahsul sıralaması, girdiğiniz değerlere dayalı bir model tahminidir. Yüksek skor verim garantisi vermez. Sulama ve gübreleme kararlarında arazi koşullarını, laboratuvar sonuçlarını ve uzman görüşünü birlikte değerlendirin.',
                    style: TextStyle(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline, color: _yesil),
            title: const Text('Yardım ve Destek'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const YardimEkrani()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined, color: _yesil),
            title: const Text('Açık kaynak lisansları'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Akıllı Tarım',
              applicationVersion: uygulamaSurumu,
            ),
          ),
        ],
      ),
    ),
  );
}

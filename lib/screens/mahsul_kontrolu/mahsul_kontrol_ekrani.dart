import 'package:material_ui/material_ui.dart';

import '../analiz/analiz_formu.dart';

class MahsulKontrolEkrani extends StatelessWidget {
  const MahsulKontrolEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnalizFormu(mahsulKontrolu: true);
  }
}

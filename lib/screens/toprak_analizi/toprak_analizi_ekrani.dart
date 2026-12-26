import 'package:material_ui/material_ui.dart';

import '../analiz/analiz_formu.dart';

class ToprakAnaliziEkrani extends StatelessWidget {
  const ToprakAnaliziEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnalizFormu(mahsulKontrolu: false);
  }
}

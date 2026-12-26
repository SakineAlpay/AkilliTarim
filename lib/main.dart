import 'package:material_ui/material_ui.dart';

import 'config/api_config.dart';
import 'screens/kimlik/baslangic_ekrani.dart';
import 'utils/tema.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Akıllı Tarım',

      debugShowCheckedModeBanner: false,

      scrollBehavior: const MaterialScrollBehavior()
          .copyWith(overscroll: false),

      theme: UygulamaTemasi.acikTema,

      home: const BaslangicEkrani(
        baseUrl: ApiConfig.temelAdres,
      ),
    );
  }
}
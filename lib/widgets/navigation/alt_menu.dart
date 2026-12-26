
import 'package:material_ui/material_ui.dart';
import '../../utils/renkler.dart';

class AltMenu extends StatelessWidget {

  final int seciliIndex;
  final ValueChanged<int> secimDegisti;

  const AltMenu({
    super.key,
    required this.seciliIndex,
    required this.secimDegisti,
  });

  @override
  Widget build(BuildContext context) {
    return Container(

      decoration: BoxDecoration(
        color: UygulamaRenkleri.beyaz,

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),

      child: NavigationBarTheme(
        data: NavigationBarThemeData(

          // Seçili ikonun arka planı
          indicatorColor: const Color(0xFFE5EFDE),

          // Menü yazılarının tasarımı
          labelTextStyle:
              WidgetStateProperty.resolveWith<TextStyle>(
            (durumlar) {

              final secili = durumlar.contains(
                WidgetState.selected,
              );

              return TextStyle(
                fontSize: 11,

                fontWeight: secili
                    ? FontWeight.bold
                    : FontWeight.w500,

                color: secili
                    ? UygulamaRenkleri.anaRenk
                    : const Color(0xFF68766A),
              );
            },
          ),

          // Menü ikonlarının tasarımı
          iconTheme:
              WidgetStateProperty.resolveWith<IconThemeData>(
            (durumlar) {

              final secili = durumlar.contains(
                WidgetState.selected,
              );

              return IconThemeData(
                size: 25,

                color: secili
                    ? UygulamaRenkleri.anaRenk
                    : const Color(0xFF68766A),
              );
            },
          ),
        ),

        child: NavigationBar(

          height: 65,

          elevation: 0,

          backgroundColor: UygulamaRenkleri.beyaz,

          selectedIndex: seciliIndex,

          onDestinationSelected: secimDegisti,

          animationDuration: const Duration(
            milliseconds: 250,
          ),

          labelBehavior:
              NavigationDestinationLabelBehavior.alwaysShow,

          destinations: const [

            // Ana sayfa
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Ana Sayfa',
            ),

            // Tarlalarım
            NavigationDestination(
              icon: Icon(Icons.agriculture_outlined),
              selectedIcon: Icon(Icons.agriculture),
              label: 'Tarlalarım',
            ),

            // Takvim
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Takvim',
            ),

            // Ayarlar
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Ayarlar',
            ),
          ],
        ),
      ),
    );
  }
}

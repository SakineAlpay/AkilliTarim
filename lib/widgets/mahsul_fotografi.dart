import 'package:material_ui/material_ui.dart';

import '../config/api_config.dart';

Widget mahsulFotografi(String yol, {double boy = 48, double? en}) {
  Widget hata(BuildContext context, Object e, StackTrace? stack) =>
      const Center(child: Icon(Icons.eco_outlined));
  return SizedBox(
    width: en ?? boy,
    height: boy,
    child: yol.startsWith('/static/mahsuller/')
        ? Image.network(
            '${ApiConfig.temelAdres}$yol',
            fit: BoxFit.cover,
            errorBuilder: hata,
          )
        : Image.asset(yol, fit: BoxFit.cover, errorBuilder: hata),
  );
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OturumServisi {
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _tokenAnahtari =
      'akilli_tarim_access_token';

  // Tokeni guvenli depolamaya kaydet
  Future<void> tokenKaydet(String token) async {
    await _storage.write(
      key: _tokenAnahtari,
      value: token,
    );
  }

  // Kayitli tokeni oku
  Future<String?> tokenGetir() async {
    return await _storage.read(
      key: _tokenAnahtari,
    );
  }

  // Kayitli token var mi?
  Future<bool> tokenVarMi() async {
    final token = await tokenGetir();

    return token != null && token.isNotEmpty;
  }

  // Yerel oturumu temizle
  Future<void> oturumuTemizle() async {
    await _storage.delete(
      key: _tokenAnahtari,
    );
  }
}
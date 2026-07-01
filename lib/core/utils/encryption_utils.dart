import 'package:encrypt/encrypt.dart';

class EncryptionUtils {
  static const String _keyString = "abcdefghijklmnop";

  static String encryptPassword(String password) {
    final key = Key.fromUtf8(_keyString);
    // mode: ECB, padding: Pkcs7
    final encrypter = Encrypter(AES(key, mode: AESMode.ecb, padding: 'PKCS7'));
    
    final encrypted = encrypter.encrypt(password);
    return encrypted.base64;
  }
}

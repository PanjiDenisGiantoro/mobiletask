import 'package:flutter/foundation.dart';

/// Mode hanya-lihat: masa aktif / free trial perusahaan habis. User tetap
/// bisa login dan melihat data, tapi server menolak tambah/ubah/hapus
/// (403 `read_only: true`) sampai langganan diperpanjang.
///
/// Diisi dari `read_only` di `GET /auth/me`, status `/billing/subscription`,
/// dan setiap respons 403 `read_only` dari API.
class AccessState extends ChangeNotifier {
  AccessState._();
  static final AccessState instance = AccessState._();

  static const defaultMessage =
      'Masa aktif / free trial perusahaan Anda sudah habis, jadi sekarang hanya bisa melihat data. '
      'Tambah, ubah, dan hapus data dinonaktifkan sampai langganan diperpanjang.';

  bool _readOnly = false;
  String _message = defaultMessage;

  bool get readOnly => _readOnly;
  String get message => _message;

  /// Dipanggil saat server menolak aksi karena masa aktif habis; dipasang
  /// di `main.dart` untuk menampilkan popup ajakan perpanjang.
  void Function(String message)? onBlocked;

  void set(bool value, {String? message}) {
    final msg = (message == null || message.isEmpty) ? _message : message;
    if (_readOnly == value && _message == msg) return;
    _readOnly = value;
    _message = msg;
    notifyListeners();
  }

  /// Respons 403 `read_only` dari server.
  void blocked(String? message) {
    set(true, message: message);
    onBlocked?.call(_message);
  }

  void clear() => set(false, message: defaultMessage);

  /// Periksa respons galat API; true bila ini penolakan mode hanya-lihat.
  bool inspect(int statusCode, Object? decoded) {
    if (statusCode != 403 || decoded is! Map) return false;
    final ro = decoded['read_only'];
    if (ro != true && ro != 1) return false;
    final m = decoded['message'] ?? decoded['error'];
    blocked(m is String ? m : null);
    return true;
  }
}

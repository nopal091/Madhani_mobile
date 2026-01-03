import 'package:flutter/foundation.dart';

/// File konfigurasi utama aplikasi.
/// Semua pengaturan koneksi API dan endpoint pusat diatur dari sini.
/// Cukup ubah `baseUrl` ketika IP server berubah.
class AppConfig {
  /// -------------------------------
  /// 🖥️ BASE URL UTAMA API BACKEND
  /// -------------------------------
  ///
  /// Ganti alamat IP sesuai kondisi:
  /// - Jika pakai emulator Android: gunakan 10.0.2.2
  /// - Jika pakai HP fisik: gunakan IP WiFi laptop kamu
  /// - Jika backend sudah online (hosting), masukkan domain kamu
  ///
  static const String baseUrl = 'http://10.100.196.216:8000/api';

  /// -------------------------------
  /// 📦 ENDPOINT UTAMA (TEMPLATE)
  /// -------------------------------
  ///
  /// Fungsi pembantu untuk menggabungkan baseUrl dengan endpoint spesifik.
  static String endpoint(String path) => '$baseUrl/$path';

  /// -------------------------------
  /// 🔐 AUTH (LOGIN / REGISTER)
  /// -------------------------------
  static String get login => endpoint('login');
  static String get register => endpoint('register');
  static String get logout => endpoint('logout');

  /// -------------------------------
  /// 👤 CUSTOMER / USER
  /// -------------------------------
  static String get customers => endpoint('customers');
  static String customerDetail(int id) => endpoint('customers/$id');

  /// -------------------------------
  /// 💰 TRANSAKSI
  /// -------------------------------
  static String get transaksi => endpoint('transaksi');
  static String transaksiDetail(int id) => endpoint('transaksi/$id');
  static String get transaksiCreate => endpoint('transaksi/create');

  /// -------------------------------
  /// 🧾 PRICE LIST / DISKON / DLL
  /// -------------------------------
  static String get priceList => endpoint('price_list');
  static String get diskon => endpoint('diskon');

  /// -------------------------------
  /// ⚙️ DEBUGGING INFO (optional)
  /// -------------------------------
  ///
  /// Fungsi ini hanya membantu kamu mengecek URL aktif saat ini di console.
  static void printCurrentConfig() {
    if (kDebugMode) {
      print('🔗 Base API URL: $baseUrl');
    }
  }
}

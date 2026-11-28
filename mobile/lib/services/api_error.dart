import 'package:dio/dio.dart';

/// Converts any thrown object into a short, user-friendly Indonesian message.
/// Raw `DioException` / `SocketException` text is never shown to the user.
String friendlyError(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Gagal terhubung ke server lokal. Pastikan backend sedang berjalan.';
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode;
        if (code != null && code >= 500) {
          return 'Server sedang bermasalah (kode $code). Coba lagi sebentar.';
        }
        if (code == 401) return 'Sesi Anda berakhir. Silakan masuk kembali.';
        if (code == 404) return 'Data tidak ditemukan.';
        if (code == 422) return 'Data yang dikirim tidak valid.';
        return 'Permintaan ditolak server (kode $code).';
      case DioExceptionType.cancel:
        return 'Permintaan dibatalkan.';
      default:
        return 'Gagal terhubung ke server lokal.';
    }
  }
  return 'Terjadi kesalahan tak terduga. Coba lagi.';
}

/// Messages specific to the login/register forms.
String authErrorMessage(Object error, {bool isRegister = false}) {
  if (error is DioException && error.type == DioExceptionType.badResponse) {
    final code = error.response?.statusCode;
    if (!isRegister && code == 401) return 'Email atau password salah.';
    if (isRegister && code == 400) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }
    if (code == 422) return 'Data tidak valid. Periksa kembali isian Anda.';
  }
  return friendlyError(error);
}

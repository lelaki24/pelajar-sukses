/// Path aset milik pengguna. File asli tidak pernah diubah oleh aplikasi.
class AppAssets {
  const AppAssets._();

  static const String logo = 'assets/images/Logo_Pelajar_Sukses.jpg';
}

/// Kunci penyimpanan lokal (SharedPreferences) yang dipakai aplikasi.
class PrefKeys {
  const PrefKeys._();

  static const String nickname = 'user_nickname';
  static const String educationLevel = 'education_level';
  static const String firstLaunchDone = 'first_launch_done';
  static const String dailyJajanLimit = 'daily_jajan_limit';
  static const String dailyJajanSetAt = 'daily_jajan_set_at';
  static const String transactions = 'transactions_json';
}

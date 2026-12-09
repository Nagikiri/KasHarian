// Jangan simpan rahasia di config
class AppConfig {
  static const String env = String.fromEnvironment('ENV', defaultValue: 'dev');
  static const String dbName = String.fromEnvironment(
    'DB_NAME',
    defaultValue: 'kasharian_dev.db',
  );
  static const bool dataContoh = bool.fromEnvironment(
    'DATA_CONTOH',
    defaultValue: true,
  );

  static const bool isDev = env == 'dev';
  static const bool isProd = env == 'prod';

  static const String geminiKey = String.fromEnvironment('GEMINI_API_KEY');
  // Tanpa key, pakai jawaban contoh
  static const bool modeContohAi = geminiKey == '';
}

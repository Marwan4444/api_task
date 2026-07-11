import 'dart:developer' as developer;

abstract class Log {
  static void debug(String message) {
    developer.log('🐞 [DEBUG]: $message');
  }

  static void info(String message) {
    developer.log('ℹ️ [INFO]: $message');
  }

  static void error(String message) {
    developer.log('❌ [ERROR]: $message');
  }

  static void warning(String message) {
    developer.log('⚠️ [WARNING]: $message');
  }
}

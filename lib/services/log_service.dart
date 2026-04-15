import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:logger/logger.dart';

class LogService {
  static Logger logger = Logger();
  static File? _logFile;

  /// Initialize log file
  static Future<void> init() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = "${directory.path}/app_logs.txt";
    _logFile = File(path);

    if (!await _logFile!.exists()) {
      await _logFile!.create();
    }

    logger.i("Log file initialized at: $path");
    await write("---- APP STARTED ----");
  }

  /// Write log to local file
  static Future<void> write(String message) async {
    final timestamp = DateTime.now().toIso8601String();
    await _logFile?.writeAsString(
      "[$timestamp] $message\n",
      mode: FileMode.append,
    );
  }

  /// Read logs
  static Future<String> readLogs() async {
    return await _logFile?.readAsString() ?? "No logs available.";
  }

  /// Clear logs
  static Future<void> clearLogs() async {
    await _logFile?.writeAsString("");
  }
}

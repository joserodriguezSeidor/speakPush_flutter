import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  bool _initialized = false;

  Future<void> _initIfNeeded() async {
    if (_initialized) return;
    _initialized = true;

    await _tts.setLanguage('es-ES');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    // Opcional: en Android, para que salga por el altavoz si quieres:
    // await _tts.setQueueMode(1); // depende de versión
  }

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    await _initIfNeeded();
    await _tts.stop(); // para que no se solape
    await _tts.speak(text);
  }
}

import 'package:audioplayers/audioplayers.dart' as audio_players;
import 'package:just_audio/just_audio.dart' as just_audio;
import 'package:flutter/foundation.dart';
import 'app_provider.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;

  AudioService._internal();

  final audio_players.AudioPlayer _audioPlayer = audio_players.AudioPlayer();
  final audio_players.AudioPlayer _audioPlayerBackground = audio_players.AudioPlayer();
  final audio_players.AudioCache _audioCache = audio_players.AudioCache();
  final just_audio.AudioPlayer _justAudioPlayer = just_audio.AudioPlayer();

  bool _isPlaying = false;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = Duration.zero;
  String _currentAudioUrl = '';

  bool get isPlaying => _isPlaying;
  Duration get currentPosition => _currentPosition;
  Duration get totalDuration => _totalDuration;
  String get currentAudioUrl => _currentAudioUrl;

  // تهيئة الخدمة
  Future<void> initialize() async {
    try {
      // استماع لتغييرات حالة التشغيل
      _audioPlayer.onPlayerStateChanged.listen((audio_players.PlayerState state) {
        _isPlaying = state == audio_players.PlayerState.playing;
        // تحديث الواجهة
        notifyListeners();
      });

      // استماع لتغييرات الموقع
      _audioPlayer.onPositionChanged.listen((position) {
        _currentPosition = position;
        // تحديث الواجهة
        notifyListeners();
      });

      // استماع لتغييرات المدة
      _audioPlayer.onDurationChanged.listen((duration) {
        _totalDuration = duration;
        // تحديث الواجهة
        notifyListeners();
      });

      /*
      // استماع للأخطاء
      _audioPlayer.onPlayerError.listen((error) {
        debugPrint('Audio player error: $error');
        stop();
      });
      */

      // تهيئة مشغل just_audio كنسخة احتياطية
      _justAudioPlayer.playerStateStream.listen((state) {
        if (state.playing) {
          _isPlaying = true;
        } else {
          _isPlaying = false;
        }
        notifyListeners();
      });

      _justAudioPlayer.positionStream.listen((position) {
        _currentPosition = position;
        notifyListeners();
      });

      _justAudioPlayer.durationStream.listen((duration) {
        _totalDuration = duration ?? Duration.zero;
        notifyListeners();
      });

      _justAudioPlayer.playerStateStream.listen((state) {
        if (state.processingState == just_audio.ProcessingState.completed) {
          stop();
        }
      });

    } catch (e) {
      debugPrint('Error initializing audio service: $e');
    }
  }

  // تشغيل صوت
  Future<void> play(String url) async {
    try {
      _currentAudioUrl = url;

      // محاولة التشغيل باستخدام audioplayers أولاً
      await _audioPlayer.play(audio_players.UrlSource(url));

    } catch (e) {
      debugPrint('Error playing audio with audioplayers: $e');

      // إذا فشل audioplayers، جرب just_audio
      try {
        await _justAudioPlayer.setAudioSource(just_audio.AudioSource.uri(Uri.parse(url)));
        await _justAudioPlayer.play();
      } catch (e) {
        debugPrint('Error playing audio with just_audio: $e');
      }
    }
  }

  // إيقاف التشغيل مؤقتاً
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      await _justAudioPlayer.pause();
      _isPlaying = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error pausing audio: $e');
    }
  }

  // استئناف التشغيل
  Future<void> resume() async {
    try {
      await _audioPlayer.resume();
      await _justAudioPlayer.play();
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error resuming audio: $e');
    }
  }

  // إيقاف التشغيل
  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      await _justAudioPlayer.stop();
      _isPlaying = false;
      _currentPosition = Duration.zero;
      notifyListeners();
    } catch (e) {
      debugPrint('Error stopping audio: $e');
    }
  }

  // إعادة تشغيل الصوت
  Future<void> restart() async {
    try {
      await _audioPlayer.seek(Duration.zero);
      await _justAudioPlayer.seek(Duration.zero);
      await resume();
    } catch (e) {
      debugPrint('Error restarting audio: $e');
    }
  }

  // تخطي إلى موقع معين
  Future<void> seekTo(Duration position) async {
    try {
      await _audioPlayer.seek(position);
      await _justAudioPlayer.seek(position);
    } catch (e) {
      debugPrint('Error seeking audio: $e');
    }
  }

  // الحصول على تقدم التشغيل كنسبة مئوية
  double get progress {
    if (_totalDuration.inMilliseconds == 0) {
      return 0.0;
    }
    return _currentPosition.inMilliseconds / _totalDuration.inMilliseconds;
  }

  // تشغيل صوت الخلفية
  Future<void> playBackground(String url) async {
    try {
      await _audioPlayerBackground.play(audio_players.UrlSource(url));
    } catch (e) {
      debugPrint('Error playing background audio: $e');
    }
  }

  // إيقاف صوت الخلفية
  Future<void> stopBackground() async {
    try {
      await _audioPlayerBackground.stop();
    } catch (e) {
      debugPrint('Error stopping background audio: $e');
    }
  }

  // تحديث حالة التشغيل
  void updatePlayingStatus(bool isPlaying) {
    _isPlaying = isPlaying;
    notifyListeners();
  }

  // تحديث موقع التشغيل
  void updatePosition(Duration position) {
    _currentPosition = position;
    notifyListeners();
  }

  // تحديث الم الإجمالي
  void updateDuration(Duration duration) {
    _totalDuration = duration;
    notifyListeners();
  }

  // إعلام المستمعين بالتغييرات
  void notifyListeners() {
    // في تطبيق حقيقي، سيتم استخدام ChangeNotifier أو Provider هنا
    // لكننا في هذه الحالة سنقوم فقط بطباعة رسالة للتوضيح
    debugPrint('Audio service state updated');
  }
}

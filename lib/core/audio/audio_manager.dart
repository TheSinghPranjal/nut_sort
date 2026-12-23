import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Sfx {
  tap('tap'),
  select('select', volume: .7),
  lift('lift', volume: .5),
  land('land'),
  invalid('invalid', volume: .7),
  undo('undo', volume: .7),
  addBolt('add_bolt'),
  hint('hint', volume: .8),
  boltComplete('bolt_complete', volume: .9),
  victory('victory'),
  coin('coin', volume: .7),
  build('build');

  const Sfx(this.file, {this.volume = 1});

  final String file;
  final double volume;
}

/// Sound effects and music. Implementations must never throw: a device without
/// working audio still has to be playable.
abstract class AudioManager {
  void play(Sfx sfx);
  void setSoundEnabled(bool enabled);
  void setMusicEnabled(bool enabled);

  /// Silences music while the app is in the background or an ad plays.
  void setSuspended(bool suspended);
  Future<void> dispose();
}

class SilentAudioManager implements AudioManager {
  final List<Sfx> played = [];

  @override
  void play(Sfx sfx) => played.add(sfx);
  @override
  void setSoundEnabled(bool enabled) {}
  @override
  void setMusicEnabled(bool enabled) {}
  @override
  void setSuspended(bool suspended) {}
  @override
  Future<void> dispose() async {}
}

class PlayersAudioManager implements AudioManager {
  final _pools = <Sfx, AudioPool>{};
  AudioPlayer? _music;
  bool _soundOn = true;
  bool _musicOn = false;
  bool _suspended = false;
  bool _disposed = false;

  Future<void> init() async {
    try {
      // Effects layer over the music, and the player's own music keeps playing.
      // On iOS the ambient category mixes and obeys the mute switch by itself.
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
          android: const AudioContextAndroid(
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
      for (final sfx in Sfx.values) {
        if (_disposed) return;
        _pools[sfx] = await AudioPool.createFromAsset(
          path: 'audio/${sfx.file}.wav',
          maxPlayers: 3,
        );
      }
      // Nobody reads the position, and tracking it costs a callback per frame.
      final music = AudioPlayer(playerId: 'music')..positionUpdater = null;
      await music.setReleaseMode(ReleaseMode.loop);
      await music.setVolume(.32);
      await music.setSource(AssetSource('audio/music.m4a'));
      if (_disposed) {
        await music.dispose();
        return;
      }
      _music = music;
      _syncMusic();
    } catch (e) {
      if (kDebugMode) debugPrint('Audio unavailable: $e');
    }
  }

  @override
  void play(Sfx sfx) {
    final pool = _pools[sfx];
    if (!_soundOn || _suspended || pool == null) return;
    unawaited(
      pool.start(volume: sfx.volume).then((_) {}, onError: (Object _) {}),
    );
  }

  @override
  void setSoundEnabled(bool enabled) => _soundOn = enabled;

  @override
  void setMusicEnabled(bool enabled) {
    _musicOn = enabled;
    _syncMusic();
  }

  @override
  void setSuspended(bool suspended) {
    _suspended = suspended;
    _syncMusic();
  }

  void _syncMusic() {
    final music = _music;
    if (music == null) return;
    unawaited(
      (_musicOn && !_suspended ? music.resume() : music.pause()).catchError(
        (Object _) {},
      ),
    );
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    for (final pool in _pools.values) {
      await pool.dispose();
    }
    _pools.clear();
    await _music?.dispose();
    _music = null;
  }
}

/// Silent by default; the composition root installs [PlayersAudioManager].
final audioManagerProvider = Provider<AudioManager>(
  (ref) => SilentAudioManager(),
);

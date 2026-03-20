import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class AudioVoiceoverService {
  final AudioPlayer _player = AudioPlayer();
  
  // Voice URL Configuration - User will update these URLs
  static Map<String, String> voiceUrls = {
    'intro': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773413534/intro_general_jjhtlw.mp3',
    
    // Box
    'box_inhale': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773413533/box_inhale_dxjql8.mp3',
    'box_hold_1': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773413530/box_hold_1_vdgp03.mp3',
    'box_exhale': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773413530/box_exhale_b0yx2y.mp3',
    'box_hold_2': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773413530/box_hold_2_bfxp8s.mp3',
    
    // 4-7-8
    '478_inhale': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773414843/478_inhale_ijewbw.mp3',
    '478_hold': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773414843/478_hold_wcqucd.mp3',
    '478_exhale': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773414842/478_exhale_oxni3z.mp3',
    
    // Calm
    'calm_inhale': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773414843/calm_inhale_hu8qvu.mp3',
    'calm_exhale': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773414843/calm_exhale_rd777n.mp3',
    
    // Focus
    'focus_inhale': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773414844/focus_inhale_r2idnr.mp3',
    'focus_exhale': 'https://res.cloudinary.com/dn6ggohlj/video/upload/v1773414843/focus_exhale_xddzob.mp3',

    // Kaleidoscope Instructions
    'kaleidoscope_intro': 'https://example.com/voices/kaleidoscope_intro.mp3',
    'kaleidoscope_focus': 'https://example.com/voices/kaleidoscope_focus.mp3',
    'kaleidoscope_breathe': 'https://example.com/voices/kaleidoscope_breathe.mp3',
  };

  /// Plays a voice cue by its key
  Future<void> playVoiceCue(String key) async {
    final url = voiceUrls[key];
    if (url == null || url.isEmpty || url.contains('example.com')) {
      debugPrint("Voice URL for \$key is not set or invalid.");
      return;
    }

    try {
      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      debugPrint("Error playing voice cue \$key: \$e");
    }
  }

  /// Stops any currently playing voice cue
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (e) {
      debugPrint("Error stopping voice player: \$e");
    }
  }

  void dispose() {
    _player.dispose();
  }
}

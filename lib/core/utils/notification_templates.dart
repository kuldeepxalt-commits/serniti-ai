import 'dart:math';
import '../../data/models/detox_model.dart';

class NotificationTemplates {
  static final _random = Random();

  static Map<String, String> getLimitReachedTemplate(int minutes) {
    final templates = [
      {
        "title": "🎯 Goal Reached: $minutes min",
        "body": "You've hit your daily limit of $minutes minutes. Your brain deserves a break! 🌿"
      },
      {
        "title": "⏰ Time's Up ($minutes min)",
        "body": "Daily scroll limit met. Let's switch to something more peaceful. 🧘"
      },
      {
        "title": "🚀 Mission Accomplished!",
        "body": "You've used $minutes minutes today. Level up your focus by stepping away now. ✨"
      },
    ];
    return templates[_random.nextInt(templates.length)];
  }

  static Map<String, String> getWarningTemplate(int minutes, int limit) {
    final templates = [
      {
        "title": "⚠️ Watch Out ($minutes min)",
        "body": "You're at 80% of your $limit min limit. Gently wrapping up? 🧊"
      },
      {
        "title": "🌓 Sun is Setting on Scrolling",
        "body": "$minutes minutes used today. Only ${(limit - minutes)} minutes left in your budget. ⏳"
      },
      {
        "title": "🌊 Approaching the Shore",
        "body": "You've reached $minutes minutes. A mindful transition is coming up soon. 🧘"
      },
    ];
    return templates[_random.nextInt(templates.length)];
  }

  static Map<String, String> getContinuousScrollTemplate(String appName, int continuousMinutes) {
    final templates = [
      {
        "title": "🚀 $appName Deep Dive: $continuousMinutes min",
        "body": "You've been on $appName for $continuousMinutes minutes straight. Time for a quick neural reset! 🧠"
      },
      {
        "title": "🌀 The $appName Loop",
        "body": "$continuousMinutes minutes of continuous scrolling detected. Can you look at something 20 feet away? 👀"
      },
      {
        "title": "⚡ Digital Fasting Nudge",
        "body": "That's $continuousMinutes minutes on $appName. A 1-minute breathing break would be perfect right now. 🌬️"
      },
    ];
    return templates[_random.nextInt(templates.length)];
  }

  static Map<String, String> getMentalStateTemplate(MentalState state, String recommendation) {
    switch (state) {
      case MentalState.stress:
        return {
          "title": "🌙 Quiet the Noise",
          "body": "Late-night scrolling detected. Try a Nature Soundscape to help your mind settle down for sleep. 😴"
        };
      case MentalState.boredom:
        return {
          "title": "🌀 Break the Loop",
          "body": "Feeling a bit restless? The Kaleidoscope can help reset your visual focus in just 2 minutes. 🎨"
        };
      case MentalState.mentalFatigue:
        return {
          "title": "🔋 Brain Battery Low",
          "body": "Continuous scrolling is tiring. A quick Breathing session can restore your clarity. 🌬️"
        };
      case MentalState.dopamineOverload:
        return {
          "title": "⚡ High Frequency Detected",
          "body": "Lots of app switching! Try a Neural Reset to stabilize your focus. 🧘"
        };
      default:
        return {
          "title": "🌿 Mindful Check-in",
          "body": "You're doing great. Stay present and enjoy your $recommendation. ✨"
        };
    }
  }
}

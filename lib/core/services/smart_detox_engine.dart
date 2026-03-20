import 'package:serenity_ai/data/models/detox_model.dart';

class SmartDetoxEngine {
  static MentalState classifyState({
    required int sessionMinutes,
    required int openFrequency,
    required DateTime timeOfDay,
    required int totalDailyMinutes,
  }) {
    // 1. Late night scrolling -> Stress
    if (timeOfDay.hour >= 23 || timeOfDay.hour <= 4) {
      return MentalState.stress;
    }

    // 2. High Frequency opens -> Boredom (Dopamine seeking)
    if (openFrequency > 15) {
      return MentalState.boredom;
    }

    // 3. Long Session duration (>12m) -> Mental Fatigue
    if (sessionMinutes > 12) {
      return MentalState.mentalFatigue;
    }

    // 4. Heavy Daily Usage -> Dopamine Overload
    if (totalDailyMinutes > 60) {
      return MentalState.dopamineOverload;
    }

    return MentalState.stable;
  }

  static String getRecommendedActivity(MentalState state) {
    switch (state) {
      case MentalState.boredom:
        return "Kaleidoscope Therapy"; // To break the loop with visual flow
      case MentalState.dopamineOverload:
        return "Neural Reset"; // Hard reset for focus
      case MentalState.mentalFatigue:
        return "Breathing Exercise"; // To restore oxygen and focus
      case MentalState.stress:
        return "Nature Soundscape"; // Calming audio for sleep/anxiety
      case MentalState.stable:
        return "Quick Check-in";
    }
  }

  static String getDetoxScreenRoute(MentalState state) {
    switch (state) {
      case MentalState.boredom:
        return '/kaleidoscope';
      case MentalState.dopamineOverload:
        return '/neural-reset';
      case MentalState.mentalFatigue:
        return '/breathing';
      case MentalState.stress:
        return '/sound-mixer';
      default:
        return '/breathing';
    }
  }

  /// Rule-Based Focus Scoring
  /// Hardcoded rules to calculate a score from 0-100
  static Map<String, dynamic> calculateFocusScoreDetails({
    required int totalDailyMinutes,
    required int dailyLimitMinutes,
    required int maxSessionMinutes,
    required int totalOpens,
    required DateTime timeOfDay,
  }) {
    double usageScore = 50.0;
    double sessionScore = 20.0;
    double frequencyScore = 15.0;
    double timeScore = 15.0;

    // Rule 1: Limit Usage (Weight: 50 pts)
    if (dailyLimitMinutes > 0) {
      double usageRatio = totalDailyMinutes / dailyLimitMinutes;
      if (usageRatio > 1.0) {
        usageScore = 0;
      } else {
        usageScore = 50 - (usageRatio * 50);
      }
    }

    // Rule 2: Continuous Session (Weight: 20 pts)
    if (maxSessionMinutes > 20) {
      sessionScore = 0;
    } else if (maxSessionMinutes > 10) {
      sessionScore = 10;
    }

    // Rule 3: Frequency / App Switching (Weight: 15 pts)
    if (totalOpens > 40) {
      frequencyScore = 0;
    } else if (totalOpens > 20) {
      frequencyScore = 7;
    }

    // Rule 4: Late Night Usage (Weight: 15 pts)
    if (timeOfDay.hour >= 23 || timeOfDay.hour <= 4) {
      timeScore = 0;
    }

    int total = (usageScore + sessionScore + frequencyScore + timeScore).clamp(0, 100).toInt();

    return {
      'total': total,
      'usage': (usageScore / 50 * 100).toInt(),
      'session': (sessionScore / 20 * 100).toInt(),
      'frequency': (frequencyScore / 15 * 100).toInt(),
      'time': (timeScore / 15 * 100).toInt(),
    };
  }

  // Legacy wrapper for compatibility
  static int calculateFocusScore({
    required int totalDailyMinutes,
    required int dailyLimitMinutes,
    required int maxSessionMinutes,
    required int totalOpens,
    required DateTime timeOfDay,
  }) {
    return calculateFocusScoreDetails(
      totalDailyMinutes: totalDailyMinutes,
      dailyLimitMinutes: dailyLimitMinutes,
      maxSessionMinutes: maxSessionMinutes,
      totalOpens: totalOpens,
      timeOfDay: timeOfDay,
    )['total'];
  }

  static String categorizeScore(int score) {
    if (score >= 90) return "Zen Master";
    if (score >= 75) return "Mindful Sage";
    if (score >= 60) return "Focus Warrior";
    if (score >= 40) return "Highly Distracted";
    if (score >= 20) return "Dopamine Loop";
    return "Digital Burnout";
  }

  static String getStateExplanation(MentalState state, {int? sessionMinutes, int? openFrequency, int? hour, int? totalDailyMinutes}) {
    switch (state) {
      case MentalState.stress:
        return "late-night digital activity which disrupts your circadian rhythm and increases cortisol levels.";
      case MentalState.boredom:
        return "frequent app switching (${openFrequency ?? 'high'} opens today), suggesting a search for quick dopamine hits.";
      case MentalState.mentalFatigue:
        return "a continuous scrolling session longer than 15 minutes, which exhausts your prefrontal cortex.";
      case MentalState.dopamineOverload:
        return "heavy daily usage (${totalDailyMinutes ?? 'high'}m), which may be desensitizing your brain's reward system.";
      case MentalState.stable:
        return "your balanced usage patterns and mindful interaction with your device today.";
    }
  }
}

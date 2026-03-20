import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static final GeminiService _instance = GeminiService._internal();
  factory GeminiService() => _instance;
  GeminiService._internal();

  GenerativeModel? _model;

  GenerativeModel get model {
    _model ??= GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
    );
    return _model!;
  }

  /// Analyzes user's mobile usage behavior and returns a comprehensive AI report
  /// including stress prediction, behavior patterns, sleep prediction, and suggestions.
  Future<Map<String, dynamic>> analyzeUsageBehavior({
    required Map<String, int> todayAppUsage,
    required Map<String, int> weeklyAppBreakdown,
    required List<Map<String, dynamic>> weeklyHistory,
    required int dailyLimitMinutes,
    required String currentMentalState,
    required int totalTodayMinutes,
    int? totalScreenTime,
    String? sleepWindow,
    int? nightWakeups,
  }) async {
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    if (apiKey.isEmpty || apiKey == 'your_gemini_api_key_here') {
      throw Exception('GEMINI_API_KEY is not configured. Please add your API key to the .env file.');
    }

    final prompt = _buildAnalysisPrompt(
      todayAppUsage: todayAppUsage,
      weeklyAppBreakdown: weeklyAppBreakdown,
      weeklyHistory: weeklyHistory,
      dailyLimitMinutes: dailyLimitMinutes,
      currentMentalState: currentMentalState,
      totalTodayMinutes: totalTodayMinutes,
      totalScreenTime: totalScreenTime,
      sleepWindow: sleepWindow,
      nightWakeups: nightWakeups,
    );

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      debugPrint("Gemini raw response: $text");

      // Extract JSON from the response
      return _parseResponse(text);
    } catch (e) {
      debugPrint("Gemini API error: $e");
      rethrow;
    }
  }

  String _buildAnalysisPrompt({
    required Map<String, int> todayAppUsage,
    required Map<String, int> weeklyAppBreakdown,
    required List<Map<String, dynamic>> weeklyHistory,
    required int dailyLimitMinutes,
    required String currentMentalState,
    required int totalTodayMinutes,
    int? totalScreenTime,
    String? sleepWindow,
    int? nightWakeups,
  }) {
    return '''
You are an expert AI wellness analyst specializing in digital wellbeing, mental health assessment, and sleep science. Analyze the following mobile usage data for a user and provide a comprehensive wellness report.

## USER'S MOBILE USAGE DATA

### Today's App Usage (in minutes):
${todayAppUsage.entries.map((e) => '- ${e.key}: ${e.value} minutes').join('\n')}
Total today: $totalTodayMinutes minutes

### Weekly App Usage Breakdown (total minutes per app for last 7 days):
${weeklyAppBreakdown.entries.map((e) => '- ${e.key}: ${e.value} minutes').join('\n')}

### Daily Usage History (last 7 days):
${weeklyHistory.map((day) => '- ${day['date']}: ${day['totalMinutes']} minutes (Apps: ${day['apps']})').join('\n')}

### User's Settings:
- Daily Screen Limit: $dailyLimitMinutes minutes
- Current Mental State (AI-detected): $currentMentalState
- Total System Screen On Time: ${totalScreenTime ?? 'N/A'} minutes
- Inferred Sleep Window: ${sleepWindow ?? 'Unknown'}
- Nighttime Phone Interruption: ${nightWakeups ?? 0} wakeups detected

## REQUIRED ANALYSIS

Analyze ALL the above data deeply and respond ONLY with valid JSON in exactly this format (no markdown, no code blocks, just raw JSON):

{
  "stressLevel": <number 0-100>,
  "stressLabel": "<one of: Low, Moderate, High, Critical>",
  "stressDescription": "<2-3 sentence explanation of why this stress level was predicted based on the data>",
  
  "behaviorPatterns": [
    {
      "title": "<pattern name>",
      "description": "<detailed explanation of the behavior pattern detected>",
      "severity": "<low/medium/high>"
    }
  ],
  
  "sleepPrediction": {
    "estimatedBedtime": "<predicted bedtime like 11:30 PM based on late-night usage patterns>",
    "sleepQualityScore": <number 0-100>,
    "sleepQualityLabel": "<Poor/Fair/Good/Excellent>",
    "analysis": "<2-3 sentence explanation about how their phone usage affects sleep>",
    "idealBedtime": "<recommended ideal bedtime>"
  },
  
  "digitalWellbeing": {
    "overallScore": <number 0-100>,
    "label": "<Needs Attention/Fair/Good/Excellent>",
    "topConcern": "<the #1 digital wellbeing concern>",
    "positiveNote": "<one positive thing about their usage>"
  },
  
  "suggestions": [
    {
      "title": "<suggestion title>",
      "description": "<actionable suggestion>",
      "priority": "<high/medium/low>",
      "category": "<one of: sleep, stress, focus, exercise, mindfulness>"
    }
  ],
  
  "weeklyTrend": "<improving/stable/declining>",
  "motivationalMessage": "<a personalized, encouraging message for the user>"
}

Be thorough, empathetic, and data-driven in your analysis. Base sleep predictions on late-night usage patterns. Provide exactly 3-5 behavior patterns and 4-6 actionable suggestions.
''';
  }

  Map<String, dynamic> _parseResponse(String text) {
    // Try to extract JSON from the response
    String jsonStr = text.trim();

    // Remove markdown code blocks if present
    if (jsonStr.startsWith('```json')) {
      jsonStr = jsonStr.substring(7);
    } else if (jsonStr.startsWith('```')) {
      jsonStr = jsonStr.substring(3);
    }
    if (jsonStr.endsWith('```')) {
      jsonStr = jsonStr.substring(0, jsonStr.length - 3);
    }
    jsonStr = jsonStr.trim();

    // Find the first { and last }
    final startIdx = jsonStr.indexOf('{');
    final endIdx = jsonStr.lastIndexOf('}');
    if (startIdx != -1 && endIdx != -1 && endIdx > startIdx) {
      jsonStr = jsonStr.substring(startIdx, endIdx + 1);
    }

    try {
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (e) {
      debugPrint("JSON parse error: $e");
      debugPrint("Raw text: $jsonStr");
      // Return a fallback structure
      return {
        'stressLevel': 50,
        'stressLabel': 'Moderate',
        'stressDescription': 'Unable to fully parse AI response. Please try again.',
        'behaviorPatterns': [],
        'sleepPrediction': {
          'estimatedBedtime': 'N/A',
          'sleepQualityScore': 50,
          'sleepQualityLabel': 'Fair',
          'analysis': 'Unable to analyze. Please try again.',
          'idealBedtime': '10:30 PM',
        },
        'digitalWellbeing': {
          'overallScore': 50,
          'label': 'Fair',
          'topConcern': 'Unable to analyze',
          'positiveNote': 'Keep monitoring your usage!',
        },
        'suggestions': [
          {
            'title': 'Retry Analysis',
            'description': 'Please try running the analysis again for accurate results.',
            'priority': 'high',
            'category': 'mindfulness',
          }
        ],
        'weeklyTrend': 'stable',
        'motivationalMessage': 'Every step towards awareness is a step towards wellness! 🌟',
      };
    }
  }
}

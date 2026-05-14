import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;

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
    debugPrint("Gemini model initialized with API Key: ${dotenv.env['GEMINI_API_KEY']}");
    return _model!;
  }

  /// Analyzes user's mobile usage behavior and returns a comprehensive AI report
  /// including stress prediction, behavior patterns, sleep prediction, and suggestions.
  Future<Map<String, dynamic>> analyzeUsageBehavior({
    required String userName,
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
    final provider = dotenv.env['AI_PROVIDER']?.toLowerCase() ?? 'gemini';
    final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
    final groqApiKey = dotenv.env['GROQ_API_KEY'] ?? '';
    
    debugPrint("AI Provider: $provider");
    debugPrint("Gemini API Key: $apiKey");
    debugPrint("Groq API Key: $groqApiKey");

    final prompt = _buildAnalysisPrompt(
      userName: userName,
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

    debugPrint("Gemini Analysis Prompt: \n$prompt");
    debugPrint("--- End of Gemini Analysis Prompt ---");

    if (provider == 'gemini') {
      try {
        final response = await _getGeminiResponse(prompt);
        return _parseResponse(response);
      } catch (e) {
        debugPrint("Gemini failed, falling back to Groq: $e");
        if (groqApiKey.isNotEmpty && groqApiKey != 'your_groq_api_key_here') {
          final response = await _getGroqResponse(prompt);
          return _parseResponse(response);
        }
        rethrow;
      }
    } else if (provider == 'groq') {
      try {
        final response = await _getGroqResponse(prompt);
        return _parseResponse(response);
      } catch (e) {
        debugPrint("Groq failed, falling back to Gemini: $e");
        if (apiKey.isNotEmpty && apiKey != 'your_gemini_api_key_here') {
          final response = await _getGeminiResponse(prompt);
          return _parseResponse(response);
        }
        rethrow;
      }
    } else {
      throw Exception('Unsupported AI provider: $provider');
    }
  }

  Future<String> _getGeminiResponse(String prompt) async {
    final response = await model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '';
    debugPrint("Gemini RAW AI response: \n$text");
    debugPrint("--- End of Gemini RAW AI response ---");
    return text;
  }

  Future<String> _getGroqResponse(String prompt) async {
    final apiKey = dotenv.env['GROQ_API_KEY'] ?? '';
    final modelName = dotenv.env['GROQ_MODEL'] ?? 'llama-3.3-70b-versatile';
    
    if (apiKey.isEmpty || apiKey == 'your_groq_api_key_here') {
      throw Exception('GROQ_API_KEY is not configured.');
    }

    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': modelName,
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
        'temperature': 0.1,
      }),
    );

    if (response.statusCode != 200) {
      debugPrint("Groq API error: ${response.body}");
      throw Exception('Groq API error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    final text = data['choices'][0]['message']['content'] as String;
    debugPrint("Groq RAW AI response: \n$text");
    debugPrint("--- End of Groq RAW AI response ---");
    return text;
  }

  String _buildAnalysisPrompt({
    required String userName,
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
You are $userName's Personal AI Wellness Coach, an empathetic and data-driven expert in digital wellbeing, mental health, and sleep science. Your goal is to provide a deeply personalized, professional, and actionable wellness report based on their specific mobile usage patterns.

## YOUR PERSONA
- Address $userName directly and warmly.
- Be encouraging but honest about digital habits.
- Use data-driven insights to explain *why* you are making certain recommendations.
- Avoid generic advice; instead, link suggestions directly to the apps they use most.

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

Analyze ALL the above data deeply. Compare today's usage against the weekly history to find trends. Identify specific "trigger apps" that might be causing stress or sleep disruption.

Respond ONLY with valid JSON in exactly this format (no markdown, no code blocks, just raw JSON). Use simple bullet points (-) and bold text (**) within the string values for better readability:

{
  "stressLevel": <number 0-100>,
  "stressLabel": "<one of: Low, Moderate, High, Critical>",
  "stressDescription": "<Personalized explanation mentioning $userName and their specific usage trends>",
  
  "behaviorPatterns": [
    {
      "title": "<Specific pattern name>",
      "description": "<Detailed explanation mentioning apps used and the impact on $userName's wellbeing>",
      "severity": "<low/medium/high>"
    }
  ],
  
  "sleepPrediction": {
    "estimatedBedtime": "<Predicted bedtime based on their typical late-night activity>",
    "sleepQualityScore": <number 0-100>,
    "sleepQualityLabel": "<Poor/Fair/Good/Excellent>",
    "analysis": "<Specific analysis of how $userName's late-night app usage (mention apps) is affecting their recovery>",
    "idealBedtime": "<Recommended bedtime based on their detected chronotype>"
  },
  
  "digitalWellbeing": {
    "overallScore": <number 0-100>,
    "label": "<Needs Attention/Fair/Good/Excellent>",
    "topConcern": "<The #1 specific app or behavior concern for $userName>",
    "positiveNote": "<One specific positive habit found in their data>"
  },
  
  "suggestions": [
    {
      "title": "<Action-oriented title>",
      "description": "<Step-by-step actionable advice tailored to $userName's usage>",
      "priority": "<high/medium/low>",
      "category": "<one of: sleep, stress, focus, exercise, mindfulness>"
    }
  ],
  
  "weeklyTrend": "<improving/stable/declining>",
  "motivationalMessage": "<A warm, personalized note specifically for $userName about their journey today>"
}

Be thorough, deeply empathetic, and reference specific data points from their history. Provide exactly 3-5 behavior patterns and 4-6 highly specific actionable suggestions.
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

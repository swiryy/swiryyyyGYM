import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class DetectedFoodItem {
  final String name;
  final int grams;
  final int calories;
  final int protein;
  final int fat;
  final int carbs;

  const DetectedFoodItem({
    required this.name,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
  });

  factory DetectedFoodItem.fromJson(Map<String, dynamic> json) {
    return DetectedFoodItem(
      name: (json['name'] as String?) ?? 'Продукт',
      grams: (json['grams'] as num?)?.round() ?? 0,
      calories: (json['calories'] as num?)?.round() ?? 0,
      protein: (json['protein'] as num?)?.round() ?? 0,
      fat: (json['fat'] as num?)?.round() ?? 0,
      carbs: (json['carbs'] as num?)?.round() ?? 0,
    );
  }
}

class FoodAnalysisResult {
  final String dishName;
  final int calories;
  final int protein;
  final int fat;
  final int carbs;
  final List<DetectedFoodItem> items;
  final String note;

  const FoodAnalysisResult({
    required this.dishName,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.carbs,
    required this.items,
    this.note = '',
  });

  String get itemsSummary {
    if (items.isEmpty) return note;
    return items
        .map((i) => i.grams > 0 ? '${i.name} ~${i.grams} г' : i.name)
        .join(', ');
  }
}

class FoodAiException implements Exception {
  final String message;
  const FoodAiException(this.message);

  @override
  String toString() => message;
}

/// Real multimodal food photo KBJU analyzer powered by Gemini Vision API
/// with automatic model fallback and dynamic model discovery (never breaks on 404).
class FoodAiService {
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  static const _preferredModels = [
    'gemini-3.8-flash',
    'gemini-3.5-flash-lite',
    'gemini-3.6-flash',
    'gemini-2.5-flash-lite',
    'gemini-flash-latest',
  ];

  static String? _cachedWorkingModel;

  static Future<FoodAnalysisResult> analyzeFoodPhoto({
    required Uint8List imageBytes,
    required String apiKey,
    String mimeType = 'image/jpeg',
  }) async {
    final cleanKey = apiKey.replaceAll(RegExp(r'\s+'), '');
    if (cleanKey.isEmpty) {
      throw const FoodAiException(
        'Додай безкоштовний Gemini API ключ у налаштуваннях.',
      );
    }

    final b64 = base64Encode(imageBytes);

    const prompt = '''
Ти точний спортивний нутриціолог. Проаналізуй їжу на фото і оціни порцію та КБЖВ максимально реалістично.
Відповідай СТРОГО валідним JSON українською мовою без markdown-обгорток:
{
  "isFood": true,
  "dishName": "Коротка назва страви (2-4 слова)",
  "calories": 550,
  "protein": 38,
  "fat": 16,
  "carbs": 62,
  "items": [
    {"name": "Куряче філе", "grams": 150, "calories": 248, "protein": 46, "fat": 5, "carbs": 0}
  ],
  "note": "Коротка примітка (1 речення)"
}
Якщо на фото немає їжі чи напоїв з калоріями, поверни {"isFood": false, "note": "На фото не знайдено їжі"}.
''';

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inline_data': {
                'mime_type': mimeType,
                'data': b64,
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
      },
    });

    final candidates = <String>[
      if (_cachedWorkingModel != null) _cachedWorkingModel!,
      ..._preferredModels.where((m) => m != _cachedWorkingModel),
    ];

    http.Response? lastResp;
    for (final model in candidates) {
      final resp = await _callGenerateContent(model, cleanKey, body);
      lastResp = resp;
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        _cachedWorkingModel = model;
        return _parseResult(resp.body);
      }
      if (resp.statusCode == 401 || resp.statusCode == 403) {
        throw FoodAiException(_friendlyApiError(resp));
      }
      if (resp.statusCode == 404) {
        continue; // Model unavailable for this key -> try next
      }
      if (resp.statusCode == 429) {
        continue; // Quota hit on this model -> try next lite/flash model
      }
      throw FoodAiException(_friendlyApiError(resp));
    }

    // Dynamic discovery fallback: ask Gemini API what models this key can call
    final discovered = await _discoverAvailableFlashModels(cleanKey);
    for (final model in discovered) {
      if (candidates.contains(model)) continue;
      final resp = await _callGenerateContent(model, cleanKey, body);
      lastResp = resp;
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        _cachedWorkingModel = model;
        return _parseResult(resp.body);
      }
      if (resp.statusCode == 401 || resp.statusCode == 403) {
        throw FoodAiException(_friendlyApiError(resp));
      }
    }

    if (lastResp != null) {
      throw FoodAiException(_friendlyApiError(lastResp));
    }
    throw const FoodAiException('Не вдалося знайти доступну модель Gemini.');
  }

  static Future<http.Response> _callGenerateContent(
    String model,
    String apiKey,
    String body,
  ) async {
    final uri = Uri.parse('$_baseUrl/$model:generateContent');
    try {
      return await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 35));
    } catch (_) {
      throw const FoodAiException(
        'Немає з’єднання з інтернетом або сервер не відповідає.',
      );
    }
  }

  static Future<List<String>> _discoverAvailableFlashModels(
    String apiKey,
  ) async {
    try {
      final uri = Uri.parse(_baseUrl);
      final resp = await http.get(
        uri,
        headers: {'x-goog-api-key': apiKey},
      ).timeout(const Duration(seconds: 15));
      if (resp.statusCode < 200 || resp.statusCode >= 300) return const [];

      final root = Map<String, dynamic>.from(jsonDecode(resp.body) as Map);
      final models = (root['models'] as List?) ?? [];
      final flash = <String>[];
      final others = <String>[];

      for (final raw in models) {
        final m = Map<String, dynamic>.from(raw as Map);
        final methods = ((m['supportedGenerationMethods'] as List?) ?? [])
            .map((e) => e.toString())
            .toList();
        if (!methods.contains('generateContent')) continue;

        final fullName = (m['name'] as String?) ?? '';
        final id = fullName.startsWith('models/')
            ? fullName.substring('models/'.length)
            : fullName;
        final lower = id.toLowerCase();
        if (!lower.startsWith('gemini-')) continue;
        if (lower.contains('tts') ||
            lower.contains('live') ||
            lower.contains('embedding') ||
            lower.contains('image') ||
            lower.contains('omni') ||
            lower.contains('transcribe')) {
          continue;
        }
        if (lower.contains('flash')) {
          flash.add(id);
        } else {
          others.add(id);
        }
      }
      return [...flash.reversed, ...others.reversed];
    } catch (_) {
      return const [];
    }
  }

  static String _friendlyApiError(http.Response resp) {
    String? detail;
    try {
      final decoded = Map<String, dynamic>.from(jsonDecode(resp.body) as Map);
      detail = (decoded['error'] as Map?)?['message']?.toString();
    } catch (_) {}

    if (resp.statusCode == 401 || resp.statusCode == 403) {
      return 'Невірний або заблокований API ключ (${resp.statusCode}).';
    }
    if (resp.statusCode == 429) {
      return 'Ліміт запитів Gemini вичерпано — спробуй через хвилину.';
    }
    if (detail != null && detail.isNotEmpty) {
      final short = detail.length > 90 ? '${detail.substring(0, 90)}…' : detail;
      return 'Помилка ${resp.statusCode}: $short';
    }
    return 'Помилка сервера (${resp.statusCode}).';
  }

  static FoodAnalysisResult _parseResult(String responseBody) {
    try {
      final root = Map<String, dynamic>.from(jsonDecode(responseBody) as Map);
      final candidates = root['candidates'] as List?;
      if (candidates == null || candidates.isEmpty) {
        throw const FoodAiException('Не вдалося розпізнати фото.');
      }
      final parts =
          (candidates.first as Map)['content']?['parts'] as List? ?? [];
      final rawText = parts
          .map((p) => (p as Map)['text']?.toString() ?? '')
          .join()
          .trim();

      final jsonStr = _extractJsonObject(rawText);
      final parsed = Map<String, dynamic>.from(jsonDecode(jsonStr) as Map);

      if (parsed['isFood'] == false) {
        throw FoodAiException(
          (parsed['note'] as String?) ?? 'На фото не знайдено їжі.',
        );
      }

      final items = ((parsed['items'] as List?) ?? [])
          .map((e) => DetectedFoodItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      return FoodAnalysisResult(
        dishName: (parsed['dishName'] as String?)?.trim().isNotEmpty == true
            ? (parsed['dishName'] as String).trim()
            : 'Страва з фото',
        calories: (parsed['calories'] as num?)?.round() ?? 0,
        protein: (parsed['protein'] as num?)?.round() ?? 0,
        fat: (parsed['fat'] as num?)?.round() ?? 0,
        carbs: (parsed['carbs'] as num?)?.round() ?? 0,
        items: items,
        note: (parsed['note'] as String?) ?? '',
      );
    } on FoodAiException {
      rethrow;
    } catch (_) {
      throw const FoodAiException(
        'Не вдалося обробити відповідь. Спробуй сфотографувати чіткіше.',
      );
    }
  }

  static String _extractJsonObject(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start != -1 && end != -1 && end > start) {
      return raw.substring(start, end + 1);
    }
    return raw;
  }
}

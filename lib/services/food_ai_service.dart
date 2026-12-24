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

/// Real multimodal food photo KBJU analyzer powered by Gemini 2.5 Flash.
class FoodAiService {
  static const _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static Future<FoodAnalysisResult> analyzeFoodPhoto({
    required Uint8List imageBytes,
    required String apiKey,
    String mimeType = 'image/jpeg',
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      throw const FoodAiException(
        'Додай безкоштовний Gemini API ключ у налаштуваннях.',
      );
    }

    final uri = Uri.parse('$_endpoint?key=$trimmedKey');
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
        'temperature': 0.2,
        'responseMimeType': 'application/json',
      },
    });

    http.Response resp;
    try {
      resp = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 35));
    } catch (_) {
      throw const FoodAiException(
        'Немає з’єднання з інтернетом або сервер не відповідає.',
      );
    }

    if (resp.statusCode == 400 || resp.statusCode == 401 || resp.statusCode == 403) {
      throw const FoodAiException(
        'Невірний Gemini API ключ. Перевір ключ у налаштуваннях.',
      );
    }
    if (resp.statusCode == 429) {
      throw const FoodAiException(
        'Перевищено ліміт запитів Gemini. Спробуй через хвилину.',
      );
    }
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw FoodAiException('Помилка сервера (${resp.statusCode}).');
    }

    try {
      final root = Map<String, dynamic>.from(jsonDecode(resp.body) as Map);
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

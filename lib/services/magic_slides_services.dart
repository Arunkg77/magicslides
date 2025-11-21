import 'dart:convert';
import 'package:http/http.dart' as http;

class MagicSlidesService {
  static const String accessId = 'd83a6a54-5152-48eb-91a4-9333c61e060c';
  static const String apiUrl = 'https://api.magicslides.app/public/api/ppt_from_topic';

  static Future<Map<String, dynamic>> generatePresentation({
    required String topic,
    required String email,
    String? extraInfo,
    String template = 'bullet-point1',
    String language = 'en',
    int slideCount = 10,
    bool aiImages = false,
    bool imageForEachSlide = true,
    bool googleImage = false,
    bool googleText = false,
    String model = 'gpt-4',
    String presentationFor = 'business',
    String? watermarkWidth,
    String? watermarkHeight,
    String? watermarkURL,
    String? watermarkPosition,
  }) async {
    try {
      final body = {
        'topic': topic,
        'email': email,
        'accessId': accessId,
        'template': template,
        'language': language,
        'slideCount': slideCount,
        'aiImages': aiImages,
        'imageForEachSlide': imageForEachSlide,
        'googleImage': googleImage,
        'googleText': googleText,
        'model': model,
        'presentationFor': presentationFor,
      };

      // Add optional fields
      if (extraInfo != null && extraInfo.isNotEmpty) {
        body['extraInfoSource'] = extraInfo;
      }

      // Add watermark if URL is provided
      if (watermarkURL != null && watermarkURL.isNotEmpty) {
        body['watermark'] = {
          'width': watermarkWidth ?? '48',
          'height': watermarkHeight ?? '48',
          'brandURL': watermarkURL,
          'position': watermarkPosition ?? 'BottomRight',
        };
      }

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'success': true,
            'url': data['data']['url'],
            'message': data['message'] ?? 'Presentation generated successfully',
          };
        } else {
          throw Exception(data['message'] ?? 'Failed to generate presentation');
        }
      } else {
        throw Exception('HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to generate presentation: $e');
    }
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static Future<String> getAIResponse(String prompt) async {
    const apiKey = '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'; // استخدم مفتاحك من OpenAI
    const apiUrl = 'https://huggingface.co/AbdullahAbdulrahmanSifAli123/TaizUniv_chat1';

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'model': 'TaizUniv_chat1',
        'messages': [
          {'role': 'user', 'content': prompt}
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['choices'][0]['message']['content'].trim();
    } else {
      return 'حدث خطأ. الرجاء المحاولة لاحقًا.';
    }
  }
}

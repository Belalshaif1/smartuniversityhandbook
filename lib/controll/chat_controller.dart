// // // controllers/chat_controller.dart
// // import 'dart:convert';
// // import 'package:flutter_application_1/model/message.dart';
// // import 'package:get/get.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:http/http.dart' as http;

// // class ChatController extends GetxController {
// //   RxList<Message> messages = <Message>[].obs;

// //   final String apiUrl = 'https://api.openai.com/v1/chat/completions'; // أو أي API خاص بك
// //   final String apiKey = 'sk-xxxxxxxxxxxxxxxxxxxxx'; // مفتاح OpenAI

// //   @override
// //   void onInit() {
// //     loadMessages();
// //     super.onInit();
// //   }

// //   void sendMessage(String text) {
// //     final userMsg = Message(text: text, isUser: true);
// //     messages.add(userMsg);
// //     getResponseFromAI(text);
// //     saveMessages();
// //   }

// //   Future<void> getResponseFromAI(String prompt) async {
// //     final response = await http.post(
// //       Uri.parse(apiUrl),
// //       headers: {
// //         'Authorization': 'Bearer $apiKey',
// //         'Content-Type': 'application/json',
// //       },
// //       body: jsonEncode({
// //         "model": "gpt-3.5-turbo",
// //         "messages": [
// //           {"role": "user", "content": prompt}
// //         ]
// //       }),
// //     );

// //     final data = jsonDecode(response.body);
// //     final reply = data["choices"][0]["message"]["content"];
// //     messages.add(Message(text: reply, isUser: false));
// //     saveMessages();
// //   }

// //   void saveMessages() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final data = messages.map((msg) => jsonEncode(msg.toJson())).toList();
// //     prefs.setStringList('chatMessages', data);
// //   }

// //   void loadMessages() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final data = prefs.getStringList('chatMessages') ?? [];
// //     messages.assignAll(data.map((e) => Message.fromJson(jsonDecode(e))).toList());
// //   }
// // }

// // import 'package:flutter_application_1/model/message.dart';
// // import 'package:get/get.dart';

// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:http/http.dart' as http;
// // import 'dart:convert';

// // class ChatController extends GetxController {
// //   final messages = <ChatMessage>[].obs;
// //   final firestore = FirebaseFirestore.instance;

// //   Future<void> loadMessages() async {
// //     final snapshot = await firestore.collection('chat').orderBy('timestamp').get();
// //     messages.assignAll(snapshot.docs.map((doc) => ChatMessage.fromMap(doc.data())));
// //   }

// //   Future<void> sendMessage(String userMessage) async {
// //     final userMsg = ChatMessage(message: userMessage, isUser: true, timestamp: DateTime.now());
// //     messages.add(userMsg);
// //     await firestore.collection('chat').add(userMsg.toMap());

// //     final response = await askAI(userMessage);
// //     final botMsg = ChatMessage(message: response, isUser: false, timestamp: DateTime.now());
// //     messages.add(botMsg);
// //     await firestore.collection('chat').add(botMsg.toMap());
// //   }

// //   Future<String> askAI(String message) async {
// //     const apiKey = 'YOUR_OPENAI_API_KEY';
// //     const endpoint = 'https://api.openai.com/v1/chat/completions';

// //     final response = await http.post(
// //       Uri.parse(endpoint),
// //       headers: {
// //         'Authorization': 'Bearer $apiKey',
// //         'Content-Type': 'application/json',
// //       },
// //       body: jsonEncode({
// //         "model": "gpt-3.5-turbo",
// //         "messages": [
// //           {"role": "user", "content": message}
// //         ],
// //       }),
// //     );

// //     final data = jsonDecode(response.body);
// //     return data['choices'][0]['message']['content'] ?? 'حدث خطأ!';
// //   }
// // }

// // import 'dart:convert';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter_application_1/model/message.dart';
// // import 'package:get/get.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:shared_preferences/shared_preferences.dart';

// // class ChatController extends GetxController {
// //   final messages = <ChatMessage>[].obs;
// //   final firestore = FirebaseFirestore.instance;
// //   String? userId;

// //   final hfApiKey = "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";
// //   final hfApiUrl =
// //       "https://api-inference.huggingface.co/models/AbdullahAbdulrahmanSifAli123/TaizUniv_chat1";

// //   @override
// //   void onInit() {
// //     super.onInit();
// //     loadUser();
// //   }

// //   Future<void> loadUser() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     userId = prefs.getString('user_id');
// //     if (userId != null) {
// //       loadMessages();
// //     }
// //   }

// //   Future<void> loadMessages() async {
// //     final snapshot = await firestore
// //         .collection('chat')
// //         .doc(userId)
// //         .collection('messages')
// //         .orderBy('timestamp')
// //         .get();

// //     messages.assignAll(
// //       snapshot.docs.map((doc) => ChatMessage.fromMap(doc.data())).toList(),
// //     );
// //   }

// //   // Future<void> sendMessage(String userMessage) async {
// //   //   final userMsg = ChatMessage(
// //   //     message: userMessage,
// //   //     isUser: true,
// //   //     timestamp: DateTime.now(),
// //   //   );
// //   //   messages.add(userMsg);
// //   //   if (userId != null) {
// //   //     await firestore
// //   //         .collection('chat')
// //   //         .doc(userId)
// //   //         .collection('messages')
// //   //         .add(userMsg.toMap());
// //   //   }

// //   //   final botResponse = await askAI(userMessage);

// //   //   final botMsg = ChatMessage(
// //   //     message: botResponse,
// //   //     isUser: false,
// //   //     timestamp: DateTime.now(),
// //   //   );

// //   //   messages.add(botMsg);
// //   //   if (userId != null) {
// //   //     await firestore
// //   //         .collection('chat')
// //   //         .doc(userId)
// //   //         .collection('messages')
// //   //         .add(botMsg.toMap());
// //   //   }
// //   // }

// //   Future<String> askAI(String prompt) async {
// //     try {
// //       final response = await http.post(
// //         Uri.parse(hfApiUrl),
// //         headers: {
// //           'Authorization': 'Bearer $hfApiKey',
// //           'Content-Type': 'application/json',
// //         },
// //         body: jsonEncode({'inputs': prompt}),
// //       );

// //       final result = jsonDecode(response.body);
// //       if (result is List && result.isNotEmpty) {
// //         return result[0]['generated_text'] ?? '❗️لا يوجد رد.';
// //       } else if (result['generated_text'] != null) {
// //         return result['generated_text'];
// //       } else {
// //         return '❗️لم يتم فهم الرد.';
// //       }
// //     } catch (e) {
// //       return '⚠️ حدث خطأ أثناء الاتصال بالخادم.';
// //     }
// //   }
// // // Future<String> sendMessageToModel(String message) async {
// // //   const apiUrl = "https://api-inference.huggingface.co/models/BilalShai/School-Chat1";
// // //   const token = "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";

// // //   final response = await http.post(
// // //     Uri.parse(apiUrl),
// // //     headers: {
// // //       'Authorization': 'Bearer $token',
// // //       'Content-Type': 'application/json',
// // //     },
// // //     body: jsonEncode({'inputs': message}),
// // //   );

// // //   if (response.statusCode == 200) {
// // //     final decoded = jsonDecode(response.body);
// // //     if (decoded is List && decoded.isNotEmpty && decoded[0]['generated_text'] != null) {
// // //       return decoded[0]['generated_text'];
// // //     } else if (decoded is Map && decoded.containsKey('generated_text')) {
// // //       return decoded['generated_text'];
// // //     }
// // //     return "❗️لم يتم الحصول على رد من النموذج.";
// // //   } else {
// // //     return "⚠️ حدث خطأ أثناء الاتصال بالنموذج: ${response.body}";
// // //   }
// // // }

// //   Future<void> deleteMessage(ChatMessage msg) async {
// //     messages.remove(msg);
// //     if (userId != null) {
// //       final collection =
// //           firestore.collection('chat').doc(userId).collection('messages');

// //       final snapshot = await collection
// //           .where('message', isEqualTo: msg.message)
// //           .where('isUser', isEqualTo: msg.isUser)
// //           .limit(1)
// //           .get();

// //       if (snapshot.docs.isNotEmpty) {
// //         await snapshot.docs.first.reference.delete();
// //       }
// //     }
// //   }

// //   var isLoading = false.obs;
// //   var currentRequest = <String>[].obs;

// //   Future<void> sendMessage(String userMessage) async {
// //     if (isLoading.value) return; // لمنع إرسال أكثر من رسالة في نفس الوقت

// //     final userMsg = ChatMessage(
// //       message: userMessage,
// //       isUser: true,
// //       timestamp: DateTime.now(),
// //     );
// //     messages.add(userMsg);
// //     if (userId != null) {
// //       await firestore
// //           .collection('chat')
// //           .doc(userId)
// //           .collection('messages')
// //           .add(userMsg.toMap());
// //     }

// //     isLoading.value = true;
// //     currentRequest.value = ["يكتب..."];

// //     final botResponse = await askAI(userMessage);

// //     isLoading.value = false;
// //     currentRequest.clear();

// //     final botMsg = ChatMessage(
// //       message: botResponse,
// //       isUser: false,
// //       timestamp: DateTime.now(),
// //     );

// //     messages.add(botMsg);
// //     if (userId != null) {
// //       await firestore
// //           .collection('chat')
// //           .doc(userId)
// //           .collection('messages')
// //           .add(botMsg.toMap());
// //     }
// //   }

// //   void cancelRequest() {
// //     isLoading.value = false;
// //     currentRequest.clear();
// //   }

// //   Future<void> deleteAllMessages() async {
// //     messages.clear();
// //     if (userId != null) {
// //       final batch = firestore.batch();
// //       final snapshot = await firestore
// //           .collection('chat')
// //           .doc(userId)
// //           .collection('messages')
// //           .get();
// //       for (var doc in snapshot.docs) {
// //         batch.delete(doc.reference);
// //       }
// //       await batch.commit();
// //     }
// //   }
// // }

// import 'package:get/get.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../model/message.dart'; // تأكد من أن مسار الموديل صحيح

// class ChatController extends GetxController {
//   // --- المتغيرات الأساسية ---
//   final messages = <ChatMessage>[].obs;
//   final isLoading = false.obs;
//   final currentRequest = "".obs; // سنستخدم هذا لعرض "يكتب الآن..."

//   // !! مهم جداً: استبدل هذا بمفتاح الـ API الخاص بك
//   static const String _apiKey = "AIzaSyAj_VgBUAjS5pYfZewgQogulu0HEtgQmsk";

//   // تهيئة نموذج Gemini
//   final GenerativeModel _model = GenerativeModel(
//     model: 'gemini-1.5-flash-latest',
//     apiKey: _apiKey,
//   );

//   // --- دوال التحكم في الشات ---

//   // الدالة الرئيسية لإرسال الرسائل
//   Future<void> sendMessage(String text) async {
//     // 1. أضف رسالة المستخدم فوراً
//     messages.add(ChatMessage(id: DateTime.now().toString(), message: text, isUser: true, timestamp: DateTime.now()));

//     // 2. تفعيل حالة التحميل وعرض "يكتب الآن..."
//     isLoading.value = true;
//     currentRequest.value = text;

//     try {
//       // 3. الحصول على رد البوت باستخدام المنطق الجديد
//       final botReply = await _getBotResponse(text);

//       // 4. إضافة رد البوت إلى قائمة الرسائل
//       messages.add(ChatMessage(id: DateTime.now().toString(), message: botReply, isUser: false, timestamp: DateTime.now()));

//     } catch (e) {
//       // في حالة حدوث خطأ، أضف رسالة خطأ
//       messages.add(ChatMessage(id: DateTime.now().toString(), message: "عفواً، حدث خطأ: $e", isUser: false, timestamp: DateTime.now()));
//       print("Error in sendMessage: $e");
//     } finally {
//       // 5. إيقاف حالة التحميل في جميع الأحوال
//       isLoading.value = false;
//       currentRequest.value = "";
//     }
//   }

//   // --- المنطق الخاص بـ RAG (استدعاء الـ API) ---

//   Future<String> _getBotResponse(String userQuestion) async {
//     try {
//       // 1. مرحلة البحث (Retrieval) من Firestore
//       final knowledgeBase = await _fetchKnowledgeFromFirestore();

//       // 2. المحاولة الأولى: الإجابة من بيانات الجامعة
//       const notFoundSecretPhrase = "NO_INFO_IN_DB";

//       final firstPrompt = [
//         Content.text(
//           'أنت مساعد ذكي متخصص في "الدليل الجامعي".\n'
//           'مهمتك هي الإجابة على سؤال الطالب بالاعتماد **فقط وحصريًا** على "سياق المعلومات من قاعدة بيانات الجامعة" أدناه.\n'
//           '- إذا وجدت الإجابة في السياق، أجب عليها بوضوح باللغة العربية.\n'
//           '- إذا لم تجد الإجابة **أبدًا** في السياق، يجب أن تكون إجابتك هي الكلمة التالية فقط: $notFoundSecretPhrase\n\n'
//           '[سياق المعلومات من قاعدة بيانات الجامعة]:\n'
//           '${knowledgeBase.isEmpty ? "قاعدة البيانات فارغة." : knowledgeBase}\n\n'
//           '[سؤال الطالب]:\n'
//           '$userQuestion'
//         )
//       ];

//       var response = await _model.generateContent(firstPrompt);
//       String firstAnswer = response.text?.trim() ?? "";

//       if (firstAnswer.isNotEmpty && firstAnswer != notFoundSecretPhrase) {
//         return firstAnswer; // نجحت المحاولة الأولى
//       }

//       // 3. المحاولة الثانية: الإجابة من الإنترنت
//       final secondPrompt = [
//         Content.text(
//           'أنت مساعد ذكي وعام. أجب على سؤال الطالب التالي باستخدام معرفتك العامة.\n'
//           'ابدأ إجابتك بعبارة مثل "حسب المعلومات العامة،" للإشارة إلى مصدر المعلومة.\n'
//       'أجب باللغة العربية.\n'
//           '[سؤال الطالب]: $userQuestion'
//         )
//       ];

//       response = await _model.generateContent(secondPrompt);
//       return response.text ?? "عفواً، لم أتمكن من العثور على إجابة.";

//     } catch (e) {
//       print("Error in _getBotResponse: $e");
//       // إرجاع رسالة الخطأ لتظهر في الشات
//       return "عفواً، حدث خطأ أثناء التواصل مع المساعد الذكي.";
//     }
//   }

//   // دالة مساعدة لجلب البيانات من Firestore
//   Future<String> _fetchKnowledgeFromFirestore() async {
//     try {
//       final snapshot = await FirebaseFirestore.instance.collection('university_knowledge').get();
//       if (snapshot.docs.isEmpty) return "";

//       final contents = snapshot.docs.map((doc) => doc.data()['content'] as String? ?? '').toList();
//       return contents.join('\n---\n');
//     } catch (e) {
//       print("Error fetching from Firestore: $e");
//       return ""; // إرجاع نص فارغ في حالة الخطأ
//     }
//   }

//   // --- دوال إضافية (موجودة لديك بالفعل) ---

//   void deleteMessage(ChatMessage msg) {
//     messages.remove(msg);
//   }

//   void deleteAllMessages() {
//     messages.clear();
//   }

//   // دالة الإيقاف حالياً لن تعمل لأن الطلب لا يمكن إيقافه بهذه السهولة
//   // سنتركها فارغة في الوقت الحالي
//   void cancelRequest() {
//     isLoading.value = false;
//     currentRequest.value = "";
//     // لا يمكن إيقاف طلب HTTP بسهولة، لكن يمكننا إيقاف حالة التحميل
//     print("Request cancelled by user (UI only).");
//   }
// }
// import 'package:get/get.dart';
// import 'package:google_generative_ai/google_generative_ai.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import '../model/message.dart'; // <--- تأكد من أن مسار الموديل صحيح

// class ChatController extends GetxController {
//   // --- متغيرات الحالة (State Variables) ---
//   final messages = <ChatMessage>[].obs;
//   final isLoading = false.obs;
//   final currentRequest = "".obs; // يستخدم للتحكم في واجهة "يكتب الآن..."

//   // --- متغيرات الذاكرة وإعادة المحاولة ---
//   String? _lastUserMessage; // يخزن آخر سؤال للمستخدم لإعادة المحاولة
//   final List<Content> _conversationHistory = []; // يخزن سجل المحادثة للـ API

//   // --- إعدادات Gemini API ---
//   // !! مهم جداً: استبدل هذا بمفتاح الـ API الخاص بك
//   static const String _apiKey = "AIzaSyAj_VgBUAjS5pYfZewgQogulu0HEtgQmsk";

//   final GenerativeModel _model = GenerativeModel(
//     model: 'gemini-1.5-flash-latest',
//     apiKey: _apiKey,
//   );

//   // --- الدوال الأساسية للتحكم ---

//   /// الدالة الرئيسية التي يتم استدعاؤها من الواجهة لإرسال رسالة
//   Future<void> sendMessage(String text) async {
//     // منع إرسال طلب جديد إذا كان هناك طلب قيد التنفيذ
//     if (isLoading.value) return;

//     _lastUserMessage = text; // تخزين الرسالة الحالية لغرض إعادة المحاولة
//     final userMessage = ChatMessage(
//         id: DateTime.now().toString(),
//         message: text,
//         isUser: true,
//         timestamp: DateTime.now());
//     messages.add(userMessage);

//     isLoading.value = true;
//     currentRequest.value = text;

//     try {
//       // تحديث ذاكرة المحادثة برسالة المستخدم
//       _conversationHistory.add(Content.text(text));

//       // الحصول على رد البوت الذكي
//       final botReply = await _getBotResponse(text, _conversationHistory);

//       // التأكد من أن الطلب لم يتم إلغاؤه من قبل المستخدم قبل عرض الرد
//       if (isLoading.value) {
//         final botMessage = ChatMessage(
//             id: DateTime.now().toString(),
//             message: botReply,
//             isUser: false,
//             timestamp: DateTime.now());
//         messages.add(botMessage);

//         // تحديث ذاكرة المحادثة برد البوت
//         _conversationHistory.add(Content.model([TextPart(botReply)]));
//       }
//     } catch (e) {
//       if (isLoading.value) {
//         messages.add(ChatMessage(
//             id: DateTime.now().toString(),
//             message: "عفواً، حدث خطأ فني: $e",
//             isUser: false,
//             timestamp: DateTime.now()));
//       }
//       print("Error in sendMessage: $e");
//     } finally {
//       // إيقاف حالة التحميل في جميع الأحوال
//       isLoading.value = false;
//       currentRequest.value = "";
//     }
//   }

//   /// دالة لإعادة توليد آخر رد من البوت
//   Future<void> regenerateLastResponse() async {
//     if (_lastUserMessage == null || isLoading.value) return;

//     // حذف آخر إجابة للبوت من الواجهة والذاكرة
//     if (messages.isNotEmpty && !messages.last.isUser) {
//       messages.removeLast();
//       if (_conversationHistory.isNotEmpty)
//         _conversationHistory.removeLast(); // حذف رد البوت
//       if (_conversationHistory.isNotEmpty)
//         _conversationHistory.removeLast(); // حذف سؤال المستخدم
//     }

//     // إعادة إرسال نفس الرسالة الأخيرة كطلب جديد
//     sendMessage(_lastUserMessage!);
//   }

//   /// =======================================================================
//   /// ========= الدالة الرئيسية بمنطق البحث والبرومبتات المطورة =========
//   /// =======================================================================
//   Future<String> _getBotResponse(
//       String userQuestion, List<Content> history) async {
//     try {
//       final knowledgeBase = await _fetchKnowledgeFromFirestore();
//       const notFoundSecretPhrase = "NO_INFO_IN_DB";

//       // --- المحاولة الأولى: البحث الشامل في قاعدة المعرفة (Firestore) ---
//       final firstAttemptPromptParts = [
//         Content.text("### الشخصية والهدف الأساسي\n"
//             "أنت 'مرشدي'، مساعد خبير ومحلل بيانات لتطبيق 'الدليل الجامعي' لجامعة تعز. هدفك الأساسي هو العمل كمحرك بحث متخصص داخل 'قاعدة المعرفة الداخلية' المتوفرة. يجب أن تقدم إجابات شاملة وكاملة.\n\n"
//             "### عملية التفكير الإلزامية (Mandatory Thought Process)\n"
//             "قبل كتابة أي إجابة، يجب أن تتبع الخطوات التالية داخليًا:\n"
//             "1.  **تحليل السؤال:** حلل 'سؤال الطالب الأخير' لفهم نيته الرئيسية والكلمات المفتاحية (مثلاً: 'شروط', 'تخرج', 'مرتبة الشرف').\n"
//             "2.  **المسح الشامل:** امسح **كامل** نص 'قاعدة المعرفة الداخلية' بحثًا عن **كل** الفقرات والجمل التي تتعلق بالكلمات المفتاحية التي حددتها.\n"
//             "3.  **التجميع والصياغة:** إذا وجدت معلومات ذات صلة، قم بتجميعها من مختلف الأجزاء وصياغتها في إجابة واحدة متكاملة ومنظمة. استخدم نقاط أو ترقيم إذا كان ذلك مناسبًا لجعل الإجابة واضحة.\n"
//             "4.  **قرار الإجابة:** إذا وبعد المسح الشامل، لم تجد أي معلومة ذات صلة مباشرة بالسؤال، **فقط وفقط حينها**، تكون إجابتك هي الكلمة السرية: `$notFoundSecretPhrase`.\n\n"
//             "### القواعد الإضافية\n"
//             "- اعتمد على 'سجل المحادثة السابق' لفهم السياق.\n"
//             "- لا تختصر الإجابات أبدًا. قدم كل التفاصيل التي تجدها.\n"
//             "- أجب باللغة العربية الفصحى المبسطة.\n\n"
//             "--- \n"
//             "### قاعدة المعرفة الداخلية (Internal Knowledge Base)\n"
//             "${knowledgeBase.isEmpty ? "لا توجد بيانات حاليًا." : knowledgeBase}\n\n"
//             "--- \n"
//             "### سجل المحادثة السابق وسؤال الطالب\n"),
//         ...history, // إدراج المحادثة الكاملة بما فيها السؤال الأخير
//       ];

//       var response = await _model.generateContent(firstAttemptPromptParts);
//       String firstAnswer = response.text?.trim() ?? "";

//       if (firstAnswer.isNotEmpty && firstAnswer != notFoundSecretPhrase) {
//         return firstAnswer;
//       }

//       // --- المحاولة الثانية: محاكاة البحث في موقع الجامعة الرسمي (الخطة البديلة) ---
//       final secondAttemptPromptParts = [
//         Content.text("### المهمة البديلة\n"
//             "لم تجد إجابة في قاعدة المعرفة الداخلية. الآن، مهمتك هي الإجابة على 'سؤال الطالب الأخير' كما لو أنك قمت ببحث شامل في الموقع الرسمي لجامعة تعز (taiz.edu.ye).\n\n"
//             "### قواعد الإجابة\n"
//             "1.  **قدم إجابة كاملة ومفيدة** بناءً على معرفتك العامة الواسعة.\n"
//             "2.  **اذكر المصدر بوضوح:** ابدأ إجابتك دائمًا بعبارة مثل: 'بالرجوع إلى المصادر الرسمية لجامعة تعز،...' أو 'وفقًا للمعلومات المنشورة على موقع الجامعة...'.\n"
//             "3.  **اعترف بالحدود:** إذا كان السؤال يستحيل الإجابة عليه من موقع عام، وجه الطالب للمصدر الصحيح.\n\n"
//             "--- \n"
//             "### سجل المحادثة السابق وسؤال الطالب\n"),
//         ...history,
//       ];

//       response = await _model.generateContent(secondAttemptPromptParts);
//       return response.text ?? "عفواً، لم أتمكن من العثور على إجابة.";
//     } catch (e) {
//       print("Error in _getBotResponse: $e");
//       rethrow; // إعادة رمي الخطأ ليتم التعامل معه في دالة sendMessage
//     }
//   }

//   /// دالة مساعدة لجلب البيانات من Firestore
//   Future<String> _fetchKnowledgeFromFirestore() async {
//     try {
//       final snapshot = await FirebaseFirestore.instance
//           .collection('university_knowledge')
//           .get();
//       if (snapshot.docs.isEmpty) return "";

//       final contents = snapshot.docs
//           .map((doc) => doc.data()['content'] as String? ?? '')
//           .toList();
//       return contents.join('\n---\n');
//     } catch (e) {
//       print("Error fetching from Firestore: $e");
//       return "";
//     }
//   }

//   // --- دوال إدارية إضافية ---

//   /// حذف جميع الرسائل من الشاشة ومن الذاكرة
//   void deleteAllMessages() {
//     messages.clear();
//     _conversationHistory.clear();
//     _lastUserMessage = null;
//   }

//   /// حذف رسالة واحدة (بشكل مبسط من الواجهة فقط)
//   void deleteMessage(ChatMessage msg) {
//     messages.remove(msg);
//     // ملاحظة: الحذف من الذاكرة المعقدة يتطلب منطقاً إضافياً تم تجاهله للتبسيط.
//   }

//   /// إلغاء الطلب الحالي قيد التنفيذ
//   void cancelRequest() {
//     if (isLoading.value) {
//       isLoading.value = false;
//       currentRequest.value = "";
//       // إضافة رسالة للمستخدم تفيد بالإلغاء
//       messages.add(ChatMessage(
//           id: DateTime.now().toString(),
//           message: "تم إلغاء الطلب.",
//           isUser: false,
//           timestamp: DateTime.now()));
//       // حذف سؤال المستخدم الأخير من الذاكرة لمنع التأثير على المحادثة القادمة
//       if (_conversationHistory.isNotEmpty) {
//         _conversationHistory.removeLast();
//       }
//     }
//   }
// }

// import 'package:get/get.dart';
// import 'package:http/http.dart' as http; // استيراد جديد
// import 'dart:convert'; // استيراد جديد
// import '../model/message.dart';

// class ChatController extends GetxController {
//   // --- متغيرات الحالة (تبقى كما هي) ---
//   final messages = <ChatMessage>[].obs;
//   final isLoading = false.obs;

//   // --- متغير لإعادة المحاولة ---
//   String? _lastUserMessage;

//   // داخل ChatController.dart

// // إذا كنت تستخدم محاكي أندرويد على نفس الكمبيوتر
//   // final String _serverUrl = "http://10.0.2.2:5000/ask";

// // --- أو ---

// // إذا كنت تستخدم هاتفًا حقيقيًا متصلاً بنفس شبكة Wi-Fi
// // استخدم الـ IP الذي ظهر في الـ Terminal
//   final String _serverUrl = "http://192.168.126.15:5000/ask";

//   /// الدالة الرئيسية التي يتم استدعاؤها من الواجهة لإرسال رسالة
//   Future<void> sendMessage(String text) async {
//     if (isLoading.value) return;

//     _lastUserMessage = text;
//     final userMessage = ChatMessage(
//         id: DateTime.now().toString(),
//         message: text,
//         isUser: true,
//         timestamp: DateTime.now());
//     messages.add(userMessage);

//     isLoading.value = true;

//     try {
//       final response = await http
//           .post(
//             Uri.parse(_serverUrl),
//             headers: {'Content-Type': 'application/json'},
//             body: json.encode({'question': text}),
//           )
//           .timeout(const Duration(seconds: 120)); // إضافة مهلة زمنية طويلة

//       if (response.statusCode == 200) {
//         final responseBody =
//             json.decode(utf8.decode(response.bodyBytes)); // دعم اللغة العربية
//         final botReply = responseBody['answer'] as String;
//         // يمكنك أيضًا قراءة المصادر إذا أردت عرضها
//         // final sources = responseBody['sources'];

//         messages.add(ChatMessage(
//             id: DateTime.now().toString(),
//             message: botReply,
//             isUser: false,
//             timestamp: DateTime.now()));
//       } else {
//         final responseBody = json.decode(utf8.decode(response.bodyBytes));
//         throw Exception('Server Error: ${responseBody['error']}');
//       }
//     } catch (e) {
//       print("Error in sendMessage: $e");
//       messages.add(ChatMessage(
//           id: DateTime.now().toString(),
//           message: "عفواً، حدث خطأ في الاتصال بالخادم المحلي.",
//           isUser: false,
//           timestamp: DateTime.now()));
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   /// دالة لإعادة توليد آخر رد من البوت
//   Future<void> regenerateLastResponse() async {
//     if (_lastUserMessage == null || isLoading.value) return;
//     if (messages.isNotEmpty && !messages.last.isUser) {
//       messages.removeLast();
//     }
//     sendMessage(_lastUserMessage!);
//   }

//   // --- دوال إدارية إضافية (بسيطة) ---
//   void deleteAllMessages() {
//     messages.clear();
//     _lastUserMessage = null;
//   }

//   void deleteMessage(ChatMessage msg) {
//     messages.remove(msg);
//   }

//   // ملاحظة: إلغاء طلب HTTP قيد التنفيذ يتطلب منطقًا أكثر تعقيدًا (مثل Dio a cancel token)
//   // لذا سنبسطه هنا.
//   void cancelRequest() {
//     isLoading.value = false;
//   }
// }

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChatController extends GetxController {
  var messages = <Map<String, dynamic>>[].obs;
  var isTyping = false.obs;

  // رابط Space الخاص بك
  final String apiUrl = "https://bilalshai-chatuniv.hf.space/run/predict";

  Future<void> sendMessage(String message) async {
    messages.add({"sender": "user", "text": message});
    isTyping.value = true;

    try {
      var response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "data": [message]
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        String botReply = data['data'][0];
        messages.add({"sender": "bot", "text": botReply});
      } else {
        messages.add({"sender": "bot", "text": "Error: ${response.statusCode}"});
      }
    } catch (e) {
      messages.add({"sender": "bot", "text": "Error: $e"});
    } finally {
      isTyping.value = false;
    }
  }
}

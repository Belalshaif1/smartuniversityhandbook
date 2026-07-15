// // import 'package:flutter/material.dart';
// // import 'package:flutter_application_1/main.dart';
// // import 'package:flutter_application_1/them/darkthem.dart';
// // import 'package:flutter_application_1/them/lightthem.dart';
// // // import 'package:flutter_application_1/screen/home.dart';
// // // import 'package:flutter_application_1/screen/welcom_screen.dart';
// // import 'package:flutter_application_1/widget/my_button.dart';
// // import 'package:get/get.dart';
// // // import 'package:get/get.dart';

// // class ChatScreen extends StatefulWidget {
// //   static const String chatScreenRout = 'chat_secreen';

// //   const ChatScreen({super.key});

// //   @override
// //   State<ChatScreen> createState() => _ChatScreenState();
// // }

// // class _ChatScreenState extends State<ChatScreen> {
// //   ThemeData appTheme = lightTheme;
// //   @override
// //   void initState() {
// //     massegeText = MassegeText;
// //     appTheme = (appTheme == lightTheme) ? darkTheme : lightTheme;
// //   }

// //   String? MassegeText = 'welcom';
// //   late String? massegeText;
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       // appBar: AppBar(
// //       //   backgroundColor: Color(0xFF2A2F4F),
// //       //   title: Text(
// //       //     'محادثاتي',
// //       //     style: TextStyle(color: Colors.white),
// //       //   ),
// //       //   leading: Builder(
// //       //     builder: (context) => IconButton(
// //       //       icon: Icon(Icons.menu, color: Colors.white),
// //       //       onPressed: () => Scaffold.of(context).openDrawer(),
// //       //     ),
// //       //   ),
// //       //   actions: [
// //       //     IconButton(
// //       //       icon: Icon(Icons.search, color: Colors.white),
// //       //       onPressed: () {
// //       //         // هنا ممكن تفتح صفحة البحث أو نافذة showDialog للبحث
// //       //         Get.snackbar('بحث', 'ميزة البحث لم تُفعّل بعد 😅',
// //       //             backgroundColor: Colors.white,
// //       //             colorText: Colors.black,
// //       //             snackPosition: SnackPosition.TOP);
// //       //       },
// //       //     ),
// //       //   ],
// //       // ),

// //       appBar: AppBar(
// //         // backgroundColor:appTheme,

// //         title: Row(
// //           children: [
// //             // Image.asset(
// //             //   'images/كلية الطب .png',
// //             //   height: 25,
// //             // ),
// //             SizedBox(
// //               width: 10,
// //             ),
// //             Text('Chat'.tr),
// //           ],
// //         ),
// //         actions: [
// //           IconButton(
// //             onPressed: () {},
// //             icon: MyButton(
// //                 color: Colors.yellow[800]!,
// //                 titel: 'Sin In'.tr,
// //                 onpressed: () {
// //                   // Navigator.push(
// //                   //     context, MaterialPageRoute(builder: (context) => Home()));
// //                 }),
// //             iconSize: 20,
// //           )
// //         ],
// //       ),

// //       body: SafeArea(
// //           child: Column(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         crossAxisAlignment: CrossAxisAlignment.stretch,
// //         children: [
// //           Container(
// //             margin: EdgeInsets.only(bottom: 15),
// //             child: MassegLine(),
// //             // child: Text(massegeText!),
// //           ),
// //           Container(
// //             margin: EdgeInsets.symmetric(horizontal: 30),
// //             decoration: BoxDecoration(
// //                 border: Border(
// //                     top: BorderSide(color: Colors.orange, width: 2),
// //                     bottom: BorderSide(color: Colors.orange, width: 4),
// //                     left: BorderSide(color: Colors.orange, width: 2),
// //                     right: BorderSide(color: Colors.orange, width: 2)),
// //                 borderRadius: BorderRadius.all(Radius.circular(20))),
// //             child: Row(
// //               crossAxisAlignment: CrossAxisAlignment.center,
// //               children: [
// //                 Expanded(
// //                   child: TextField(
// //                     // controller: massegaTextController,
// //                     onChanged: (val) {
// //                       MassegeText = val;
// //                     },
// //                     decoration: InputDecoration(
// //                         contentPadding: EdgeInsets.symmetric(horizontal: 10),
// //                         hintText: 'Write Your massega'.tr,
// //                         border: InputBorder.none),
// //                   ),
// //                 ),
// //                 TextButton(
// //                     onPressed: () {
// //                       massegeText = MassegeText;
// //                     },
// //                     child: Icon(Icons.send)
// //                     //     Text(
// //                     //   'Send',
// //                     //   style: TextStyle(
// //                     //       color: Colors.blue[400],
// //                     //       fontWeight: FontWeight.bold,
// //                     //       fontSize: 18),
// //                     // ),
// //                     )
// //               ],
// //             ),
// //           )
// //         ],
// //       )),
// //     );
// //   }
// // }

// // // class MassegaStreemBuilder extends StatelessWidget {
// // //   const MassegaStreemBuilder({super.key});

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return StreamBuilder<QuerySnapshot>(stream:_fi, builder: builder);
// // //   }
// // // }
// // class MassegLine extends StatelessWidget {
// //   const MassegLine({this.text, this.sender, super.key});
// //   final String? sender;
// //   final String? text;

// //   @override
// //   Widget build(BuildContext context) {
// //     return Padding(
// //       padding: const EdgeInsets.all(10),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.end,
// //         children: [
// //           Text(
// //             '$sender',
// //             style: TextStyle(fontSize: 12, color: Colors.black45),
// //           ),
// //           Material(
// //             elevation: 5,
// //             borderRadius: BorderRadius.only(
// //               topLeft: Radius.circular(30),
// //               bottomLeft: Radius.circular(30),
// //               bottomRight: Radius.circular(30),
// //             ),
// //             color: Colors.blue[800],
// //             child: Padding(
// //               padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
// //               child: Text(
// //                 '$text',
// //                 style: TextStyle(fontSize: 15, color: Colors.white),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // import 'package:flutter/material.dart';
// // import 'package:flutter_application_1/controll/chat_controller.dart';
// // import 'package:flutter_application_1/model/ai_service.dart';
// // import 'package:flutter_application_1/them/darkthem.dart';
// // import 'package:flutter_application_1/them/lightthem.dart';
// // import 'package:get/get.dart';

// // class ChatScreen extends StatefulWidget {
// //   const ChatScreen({super.key});

// //   @override
// //   State<ChatScreen> createState() => _ChatScreenState();
// // }

// // class _ChatScreenState extends State<ChatScreen> {
// //   ThemeData appTheme = lightTheme;
// //   final ChatController controller = Get.put(ChatController());
// //   final TextEditingController _controller = TextEditingController();

// //   List<Map<String, String>> messages = [];

// //   void _sendMessage() async {
// //     final userInput = _controller.text.trim();
// //     if (userInput.isEmpty) return;

// //     setState(() {
// //       messages.add({'sender': 'You', 'text': userInput});
// //       _controller.clear();
// //     });

// //     final aiReply = await AIService.getAIResponse(userInput);

// //     setState(() {
// //       messages.add({'sender': 'AI', 'text': aiReply});
// //     });
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text('Chat'.tr),
// //       ),
// //       body: SafeArea(
// //         child: Column(
// //           children: [
// //             Expanded(
// //               child: ListView.builder(
// //                 itemCount: messages.length,
// //                 itemBuilder: (context, index) {
// //                   final msg = messages[index];
// //                   return MassegLine(
// //                     sender: msg['sender'],
// //                     text: msg['text'],
// //                   );
// //                 },
// //               ),
// //             ),
// //             Container(
// //               margin: const EdgeInsets.all(12),
// //               padding: const EdgeInsets.symmetric(horizontal: 8),
// //               decoration: BoxDecoration(
// //                 border: Border.all(color: Colors.orange, width: 2),
// //                 borderRadius: BorderRadius.circular(20),
// //               ),
// //               child: Row(
// //                 children: [
// //                   Expanded(
// //                     child: TextField(
// //                       controller: _controller,
// //                       decoration: InputDecoration(
// //                           hintText: 'Write Your message'.tr,
// //                           border: InputBorder.none),
// //                     ),
// //                   ),
// //                   IconButton(
// //                     icon: const Icon(Icons.send),
// //                     onPressed: _sendMessage,
// //                   )
// //                 ],
// //               ),
// //             )
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class MassegLine extends StatelessWidget {
// //   const MassegLine({this.text, this.sender, super.key});
// //   final String? sender;
// //   final String? text;

// //   @override
// //   Widget build(BuildContext context) {
// //     final isUser = sender == 'You';
// //     return Align(
// //       alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
// //       child: Padding(
// //         padding: const EdgeInsets.all(10),
// //         child: Column(
// //           crossAxisAlignment:
// //               isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
// //           children: [
// //             Text(
// //               '$sender',
// //               style: const TextStyle(fontSize: 12, color: Colors.black45),
// //             ),
// //             Material(
// //               elevation: 5,
// //               borderRadius: BorderRadius.only(
// //                 topLeft: const Radius.circular(30),
// //                 bottomLeft: isUser ? const Radius.circular(30) : Radius.zero,
// //                 bottomRight: isUser ? Radius.zero : const Radius.circular(30),
// //                 topRight: const Radius.circular(30),
// //               ),
// //               color: isUser ? Colors.blue[800] : Colors.grey[600],
// //               child: Padding(
// //                 padding:
// //                     const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
// //                 child: Text(
// //                   '$text',
// //                   style: const TextStyle(fontSize: 15, color: Colors.white),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/controll/chat_controller.dart';
// import 'package:get/get.dart';

// class ChatScreen extends StatelessWidget {
//   final controller = Get.put(ChatController());
//   final inputController = TextEditingController();

//   ChatScreen({super.key}) {
//     controller.loadMessages();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Chat'.tr)),
//       body: Column(
//         children: [
//           Expanded(
//             child: Obx(() {
//               return ListView.builder(
//                 itemCount: controller.messages.length,
//                 itemBuilder: (context, index) {
//                   final msg = controller.messages[index];
//                   return Align(
//                     alignment: msg.isUser
//                         ? Alignment.centerRight
//                         : Alignment.centerLeft,
//                     child: Container(
//                       margin: const EdgeInsets.symmetric(
//                           vertical: 5, horizontal: 10),
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: msg.isUser
//                             ? Colors.blueAccent
//                             : Colors.grey.shade300,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Text(msg.message,
//                           style: TextStyle(
//                               color: msg.isUser ? Colors.white : Colors.black)),
//                     ),
//                   );
//                 },
//               );
//             }),
//           ),
//           Container(
//             margin: const EdgeInsets.all(12),
//             padding: const EdgeInsets.symmetric(horizontal: 8),
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.orange, width: 2),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: inputController,
//                     decoration: InputDecoration(
//                         hintText: 'Write Your message'.tr,
//                         border: InputBorder.none),
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.send),
//                   onPressed: () {
//                     final text = inputController.text.trim();
//                     if (text.isNotEmpty) {
//                       controller.sendMessage(text);
//                       inputController.clear();
//                     }
//                   },
//                 ),
//               ],
//             ),
//           )
//           // Row(
//           //   children: [
//           //     Expanded(
//           //       child: TextField(
//           //         controller: inputController,
//           //         decoration: InputDecoration(hintText: 'write_message'.tr),
//           //       ),
//           //     ),
//           //     IconButton(
//           //       icon: const Icon(Icons.send),
//           //       onPressed: () {
//           //         final text = inputController.text.trim();
//           //         if (text.isNotEmpty) {
//           //           controller.sendMessage(text);
//           //           inputController.clear();
//           //         }
//           //       },
//           //     ),
//           //   ],
//           // ),
//         ],
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_application_1/model/message.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:get/get.dart';
// import '../controll/chat_controller.dart';

// class ChatScreen extends StatelessWidget {
//   final controller = Get.put(ChatController());
//   final inputController = TextEditingController();

//   ChatScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Smart Assistant".tr),
//         actions: [
//           // --- جديد: زر لحذف المحادثة في الـ AppBar ---
//           IconButton(
//             icon: const Icon(Icons.delete_forever),
//             onPressed: () => controller.deleteAllMessages(),
//             tooltip: "حذف المحادثة",
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: Obx(() => ListView.builder(
//               reverse: true, // عرض الرسائل من الأسفل للأعلى
//               padding: const EdgeInsets.all(10),
//               itemCount: controller.messages.length,
//               itemBuilder: (context, index) {
//                 final reversedIndex = controller.messages.length - 1 - index;
//                 final msg = controller.messages[reversedIndex];

//                 // --- جديد: التحقق إذا كانت هذه آخر رسالة من البوت ---
//                 final isLastBotMessage = reversedIndex == controller.messages.length - 1 && !msg.isUser;

//                 return Column(
//                   children: [
//                     GestureDetector(
//                       onLongPress: () => _showMessageOptions(context, msg),
//                       child: Align(
//                         alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
//                         child: Container(
//                           padding: const EdgeInsets.all(12),
//                           margin: const EdgeInsets.symmetric(vertical: 5),
//                           decoration: BoxDecoration(
//                             color: msg.isUser ? Colors.blue : Colors.grey.shade300,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Text(
//                             msg.message,
//                             style: TextStyle(
//                               color: msg.isUser ? Colors.white : Colors.black,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     // --- جديد: إضافة أيقونة إعادة المحاولة ---
//                     if (isLastBotMessage && !controller.isLoading.value)
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: IconButton(
//                           icon: const Icon(Icons.refresh, color: Colors.grey),
//                           onPressed: () => controller.regenerateLastResponse(),
//                           tooltip: "إعادة توليد الإجابة",
//                         ),
//                       ),
//                   ],
//                 );
//               },
//             )),
//           ),

//           // --- جديد: عرض "يكتب الآن..." مع زر الإلغاء ---
//           Obx(() {
//             if (controller.isLoading.value) {
//               return Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 color: Colors.grey.shade200,
//                 child: Row(
//                   children: [
//                     const SizedBox(
//                       height: 20,
//                       width: 20,
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     ),
//                     const SizedBox(width: 12),
//                     const Text("يفكر الآن..."),
//                     const Spacer(),
//                     IconButton(
//                       icon: const Icon(Icons.stop_circle_outlined, color: Colors.red),
//                       onPressed: () => controller.cancelRequest(),
//                       tooltip: "إلغاء الطلب",
//                     )
//                   ],
//                 ),
//               );
//             } else {
//               return const SizedBox.shrink(); // إخفاء الـ Widget إذا لم يكن هناك تحميل
//             }
//           }),

//           // --- جديد: تعطيل حقل الإدخال أثناء التحميل ---
//           Obx(() => Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: inputController,
//                     enabled: !controller.isLoading.value, // تعطيل الحقل هنا
//                     decoration: InputDecoration(
//                       hintText: controller.isLoading.value ? 'يرجى الانتظار...' : 'اكتب رسالتك'.tr,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(30),
//                         borderSide: const BorderSide(color: Colors.grey),
//                       ),
//                       filled: true,
//                       fillColor: controller.isLoading.value ? Colors.grey.shade200 : Colors.white,
//                     ),
//                     onSubmitted: (text) => _send(),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 IconButton(
//                   icon: const Icon(Icons.send),
//                   color: Theme.of(context).primaryColor,
//                   // تعطيل الزر هنا
//                   onPressed: controller.isLoading.value ? null : _send,
//                 ),
//               ],
//             ),
//           )),
//         ],
//       ),
//     );
//   }

//   void _send() {
//     final text = inputController.text.trim();
//     if (text.isNotEmpty) {
//       controller.sendMessage(text);
//       inputController.clear();
//     }
//   }

//   void _showMessageOptions(BuildContext context, ChatMessage msg) {
//     showModalBottomSheet(
//       context: context,
//       builder: (_) => Wrap(
//         children: [
//           ListTile(
//             leading: const Icon(Icons.copy),
//             title: const Text("نسخ"),
//             onTap: () {
//               Clipboard.setData(ClipboardData(text: msg.message));
//               Fluttertoast.showToast(msg: "تم النسخ");
//               Get.back();
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.delete),
//             title: const Text("حذف"),
//             onTap: () {
//               controller.deleteMessage(msg);
//               Get.back();
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  WebResourceError? _error;

  // !! هام جداً: استبدل هذا الرابط برابط الـ iframe الخاص بك من Chatbase !!
  static const String _iframeUrl =
      'https://www.chatbase.co/chatbot-iframe/fDyqdVg8sN26ip-A2YrgB';

  String get _html => '''
  <!DOCTYPE html><html lang="ar"><head><meta charset="utf-8" /><meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" /><style>html, body { height: 100%; margin: 0; padding: 0; background: #ffffff; }.wrap { position: fixed; inset: 0; }iframe { width: 100%; height: 100%; border: 0; display: block; }</style></head><body><div class="wrap"><iframe src="$_iframeUrl" allow="clipboard-write *; microphone; autoplay; encrypted-media;" allowfullscreen></iframe></div></body></html>
  ''';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() {
            _isLoading = true;
            _error = null;
          }),
          onPageFinished: (_) => setState(() {
            _isLoading = false;
          }),
          onWebResourceError: (error) => setState(() {
            _error = error;
            _isLoading = false;
          }),
        ),
      )
      ..loadHtmlString(_html);

    final platform = _controller.platform;
    if (platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      platform.setMediaPlaybackRequiresUserGesture(false);
      platform.setOnPlatformPermissionRequest((request) {
        request.grant();
      });
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _controller.loadHtmlString(_html);
  }

  @override
  Widget build(BuildContext context) {
    // أعدنا الـ Scaffold والـ AppBar لأن هذه الصفحة أصبحت مستقلة
    return Scaffold(
      appBar: AppBar(
        title: const Text('المساعد الذكي'),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (_error != null && !_isLoading)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 40, color: Colors.redAccent),
                      const SizedBox(height: 12),
                      Text(
                        'فشل تحميل الشات بوت. الرجاء المحاولة مرة أخرى.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      )
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

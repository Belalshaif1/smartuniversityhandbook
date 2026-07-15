// // models/message.dart
// class Message {
//   final String text;
//   final bool isUser;

//   Message({required this.text, required this.isUser});

//   Map<String, dynamic> toJson() => {
//         'text': text,
//         'isUser': isUser,
//       };

//   factory Message.fromJson(Map<String, dynamic> json) => Message(
//         text: json['text'],
//         isUser: json['isUser'],
//       );
// }




class ChatMessage {
  final String message;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.message, required this.isUser, required this.timestamp, required String id});

  Map<String, dynamic> toMap() {
    return {
      'message': message,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      message: map['message'],
      isUser: map['isUser'],
      timestamp: DateTime.parse(map['timestamp']), id: '',
    );
  }
}

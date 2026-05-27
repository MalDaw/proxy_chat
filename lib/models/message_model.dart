
class MessageModel {
  final String message;
  final String sender;
  final DateTime timestamp;
  final bool isMe;

  MessageModel({
    required this.message,
    required this.sender,
    required this.timestamp,
    required this.isMe

  });

}

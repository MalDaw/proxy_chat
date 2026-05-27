import 'package:flutter/material.dart';
import 'package:prox_chat/models/peer_model.dart';
import 'package:prox_chat/services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  final PeerModel peer;
  final String username;
  final ChatService chatService;
  final dynamic discoveryService;

  const ChatScreen({
    super.key,
    required this.username,
    required this.peer,
    required this.chatService,
    this.discoveryService,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late ChatService _chatService;
  final _messageController = TextEditingController();
  late final VoidCallback _messageListener;

  @override
  void initState(){
    super.initState();
    _chatService = widget.chatService;
    _messageListener = () {
      if (mounted) {
        setState(() {});
      }
    };
    _chatService.addListener(_messageListener);
    _chatService.setActivePeer(widget.peer.ipAddress);
  }

  @override
  void dispose() {
    _chatService.removeListener(_messageListener);
    _chatService.setActivePeer(null);
    _messageController.dispose();
    super.dispose();
  }

  bool get _peerIsConnected {
    final service = widget.discoveryService;
    if (service == null) return true;
    if (service is Listenable) {
      // fallback if needed
    }
    return (service.peers as List).any((peer) => peer.ipAddress == widget.peer.ipAddress);
  }

  @override
  Widget build(BuildContext context){
    final messages = _chatService.messages[widget.peer.ipAddress] ?? [];
    final isConnected = _peerIsConnected;
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(title: Text(widget.peer.username), backgroundColor: Colors.grey[850]),
      body: Column(
  children: [
    if (!isConnected)
      Container(
        color: Colors.redAccent,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        width: double.infinity,
        child: Row(
          children: [
            Icon(Icons.warning, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Expanded(child: Text('Peer jest rozłączony. Wiadomości mogą nie zostać dostarczone.', style: TextStyle(color: Colors.white, fontSize: 14))),
          ],
        ),
      ),
    Expanded(
      child: ListView.builder(
        itemCount: messages.length,
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        itemBuilder: (context, index) {
          final msg = messages[index];
          final isMe = msg.isMe;
          final bubbleColor = isMe ? Colors.blueAccent : Colors.grey[800];
          final textColor = Colors.white;
          return Container(
            margin: EdgeInsets.symmetric(vertical: 6),
            child: Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    color: bubbleColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                      bottomLeft: Radius.circular(isMe ? 12 : 0),
                      bottomRight: Radius.circular(isMe ? 0 : 12),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(msg.sender, style: TextStyle(color: textColor.withValues(alpha: 0.9), fontSize: 12)),
                      SizedBox(height: 4),
                      Text(msg.message, style: TextStyle(color: textColor)),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
    Container(
      padding: EdgeInsets.all(10),
      color: Colors.grey[900],
      child: Row(
        children: [
          Expanded(
            child: Container(
              margin: EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: _messageController,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Napisz wiadomość...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
            child: IconButton(
              color: Colors.white,
              icon: Icon(Icons.send),
              onPressed: () async {
                final text = _messageController.text.trim();
                if (text.isEmpty) return;
                try {
                  await _chatService.sendMessage(
                    widget.peer,
                    widget.username,
                    text,
                  );
                  _messageController.clear();
                } catch (error) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Błąd wysyłania: ${error.toString()}')),
                    );
                  }
                }
              },
            ),
          )
        ],
      ),
    ),
  ],
),
    );
  }
}
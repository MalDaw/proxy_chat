import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prox_chat/screens/chat_screen.dart';
import 'package:prox_chat/services/chat_service.dart';
import 'package:prox_chat/services/discovery_service.dart';

class ProximityScreen extends StatefulWidget {
  final String username;
  final DiscoveryService discoveryService;
  final ChatService chatService;

  const ProximityScreen({
    super.key,
    required this.username,
    required this.discoveryService,
    required this.chatService,
  });

  @override
  State<ProximityScreen> createState() => _ProximityScreenState();
}

class _ProximityScreenState extends State<ProximityScreen> {
  late final DiscoveryService _discoveryService;
  late final ChatService _chatService;
  late final VoidCallback _peerListener;
  late final VoidCallback _chatListener;

  @override
  void initState() {
    super.initState();
    _discoveryService = widget.discoveryService;
    _chatService = widget.chatService;
    _peerListener = () {
      if (mounted) {
        setState(() {});
      }
    };
    _chatListener = () {
      if (mounted) {
        setState(() {});
      }
    };
    _discoveryService.addListener(_peerListener);
    _chatService.addListener(_chatListener);
  }

  @override
  void dispose() {
    _discoveryService.removeListener(_peerListener);
    _chatService.removeListener(_chatListener);
    super.dispose();
  }

  @override
Widget build(BuildContext context) {
  return SafeArea(
    child: Scaffold(
      backgroundColor: Colors.grey[900],
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Text('Witaj ${widget.username}', style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
                FilledButton.icon(
                  icon: Icon(CupertinoIcons.refresh_circled, color: Colors.white),
                  label: Text('Odśwież'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    await widget.discoveryService.reset();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Odświeżono listę peerów')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _discoveryService.peers.isEmpty
              ? Center(child: Text('Szukam peerów...', style: TextStyle(color: Colors.white70)))
              : ListView.builder(
                  itemCount: _discoveryService.peers.length,
                  itemBuilder: (context, index) {
                    final peer = _discoveryService.peers[index];
                    return ListTile(
                      tileColor: Colors.grey[850],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      title: Text(peer.username, style: TextStyle(color: Colors.white)),
                      subtitle: Text(peer.ipAddress, style: TextStyle(color: Colors.white70)),
                      trailing: IconButton(
                        icon: Badge(
                          label: Text('${_chatService.unreadCount[peer.ipAddress] ?? 0}'),
                          isLabelVisible: (_chatService.unreadCount[peer.ipAddress]??0) > 0,
                          child: Icon(Icons.message, color: Colors.white)
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(
                                username: widget.username,
                                peer: peer,
                                chatService: _chatService,
                                discoveryService: _discoveryService,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    ),
  );
}
}

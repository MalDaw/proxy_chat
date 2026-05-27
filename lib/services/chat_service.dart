import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:prox_chat/models/message_model.dart';
import 'package:prox_chat/models/peer_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatService {
    final int port;
    Map<String, List<MessageModel>> messages = {};
    ServerSocket? _serverSocket;
    final List<VoidCallback> _listeners = [];
    Map<String, int> unreadCount = {};
    String? activePeerIp;

    ChatService({
      required this.port,
      VoidCallback? onMessage,
    }) {
      if (onMessage != null) {
        _listeners.add(onMessage);
      }
    }

    void addListener(VoidCallback listener) {
      _listeners.add(listener);
    }

    void removeListener(VoidCallback listener) {
      _listeners.remove(listener);
    }

    void setActivePeer(String? ip) {
      activePeerIp = ip;
      if (ip != null) {
        markAsRead(ip);
      }
    }

    void _notifyListeners() {
      for (final listener in List<VoidCallback>.from(_listeners)) {
        listener();
      }
    }

    void _listenForMessages() async {
      _serverSocket!.listen((socket){
        final ip = socket.remoteAddress.address;
        socket.listen((data) async {
          
          String raw = utf8.decode(data);
          List<String> parts = raw.split('|');
          if(parts[0] == 'MSG') {
            final msg = MessageModel(
              message: parts[2], 
              sender: parts[1], 
              timestamp: DateTime.now(), 
              isMe: false
              );
            messages.putIfAbsent(ip, () => []).add(msg);
            await _saveMessagesForIp(ip);
            if (activePeerIp == ip) {
              unreadCount[ip] = 0;
            } else {
              unreadCount[ip] = (unreadCount[ip] ?? 0) + 1;
            }
            _notifyListeners();
          }
        });
      });
    }

    void markAsRead(String ip){
      if ((unreadCount[ip] ?? 0) != 0) {
        unreadCount[ip] = 0;
        _notifyListeners();
      }
    }

    Future<void> sendMessage(PeerModel peer, String sender, String message) async {
      final socket = await Socket.connect(peer.ipAddress, peer.port);
      socket.add(utf8.encode('MSG|$sender|$message'));
      await socket.flush();
      await socket.close();

      final msg = MessageModel(
        message: message,
        sender: sender,
        timestamp: DateTime.now(),
        isMe: true,
      );
      messages.putIfAbsent(peer.ipAddress, ()=> []).add(msg);
      await _saveMessagesForIp(peer.ipAddress);
      _notifyListeners();
    }


    void start() async {
        _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, port);
        _listenForMessages();
        await _loadAllMessages();
    }

    Future<void> _saveMessagesForIp(String ip) async {
      final prefs = await SharedPreferences.getInstance();
      final list = messages[ip] ?? [];
      final encoded = list.map((m) => json.encode({
            'message': m.message,
            'sender': m.sender,
            'timestamp': m.timestamp.toIso8601String(),
            'isMe': m.isMe,
          })).toList();
      await prefs.setStringList('messages_$ip', encoded);
    }

    Future<void> _loadAllMessages() async {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((k) => k.startsWith('messages_'));
      for (final key in keys) {
        final ip = key.substring('messages_'.length);
        final list = prefs.getStringList(key) ?? [];
        messages[ip] = list.map((s) {
          final map = json.decode(s);
          return MessageModel(
            message: map['message'],
            sender: map['sender'],
            timestamp: DateTime.parse(map['timestamp']),
            isMe: map['isMe'] ?? false,
          );
        }).toList();
      }
    }

    Future<void> deleteMessagesForIp(String ip) async {
      messages.remove(ip);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('messages_$ip');
    }
}
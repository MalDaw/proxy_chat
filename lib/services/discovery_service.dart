import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:prox_chat/models/peer_model.dart';
import 'package:flutter/services.dart';

class DiscoveryService {
  static const _channel = MethodChannel('prox_chat/multicast');
  final int tickInterval = 3000; // 3 seconds
  final int timeToRemovePeer = 15000; // 15 seconds
  List<PeerModel> peers = [];
  final String username;
  final int port;
  final int chatPort;
  String? ipAddress;
  final List<VoidCallback> _listeners = [];
  void Function(String ipAddress)? onPeerRemoved;
  RawDatagramSocket? _socket;
  Timer? _timer;
  List<int> get pingMessage => utf8.encode('HELLO|$username|$chatPort');


  DiscoveryService({
    required this.username,
    required this.port,
    required this.chatPort,
    this.ipAddress,
    VoidCallback? onPeersChanged,
  }) {
    if (onPeersChanged != null) {
      _listeners.add(onPeersChanged);
    }
  }

  

  void sendPing() {
    if (_socket == null) return;
    _socket!.send(pingMessage, InternetAddress('255.255.255.255'), port);
  }

  Future<String> _getOwnIp() async {
    final interfaces = await NetworkInterface.list();
    String? fallback;
    for (var interface in interfaces) {
      for (var addr in interface.addresses) {
        if (addr.type != InternetAddressType.IPv4) continue;
        if (addr.isLoopback) continue;
        if (addr.address.startsWith('169.254')) continue;
        return addr.address;
      }
    }
    for (var interface in interfaces) {
      for (var addr in interface.addresses) {
        if (addr.type == InternetAddressType.IPv4) {
          fallback = addr.address;
          break;
        }
      }
      if (fallback != null) break;
    }
    return fallback ?? '127.0.0.1';
  }

  void _listenForPeers(){
    if(_socket == null) return;
    _socket!.listen((event){
      if(event == RawSocketEvent.read) {
        final datagram = _socket!.receive();
        if(datagram == null) return;
        final ip = datagram.address.address;
        String data = String.fromCharCodes(datagram.data);
        List<String> helloPing = data.split('|');
        if(helloPing[0] == 'HELLO' && ip != ipAddress){
          var peer = PeerModel(username: helloPing[1], port: int.parse(helloPing[2]), lastSeen: DateTime.now(), ipAddress: ip);
          if(!(peers.any((p) => p.username == helloPing[1] && p.ipAddress == ip))){
            peers.add(peer);
            _notifyListeners();
          } else {
            final index = peers.indexWhere((p) => p.username == helloPing[1] && p.ipAddress == ip);
            peers[index] = peers[index].copyWith(lastSeen: DateTime.now());
            _notifyListeners();
          }
        }
      }
    });
  }

  void _removePeer(){
      final before = peers.map((p) => p.ipAddress).toSet();
      peers = peers.where((p) => 
      DateTime.now().difference(p.lastSeen).inMilliseconds < timeToRemovePeer).toList();
      final after = peers.map((p) => p.ipAddress).toSet();
      final removed = before.difference(after);
      for (final ip in removed) {
        if (onPeerRemoved != null) onPeerRemoved!(ip);
      }
      _notifyListeners();
  }

  Future<void> _initSocket() async {
    _socket?.close();
    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port);
    _socket!.broadcastEnabled = true;
    ipAddress = await _getOwnIp();
    _listenForPeers();
  }

  Future<void> reset() async {
    try {
      await _channel.invokeMethod('acquireLock');
    } catch (_) {
      // ignore lock errors
    }
    await _initSocket();
    sendPing();
  }

  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  void _notifyListeners() {
    for (final listener in List<VoidCallback>.from(_listeners)) {
      listener();
    }
  }

  void start() async {
    try {
      await _channel.invokeMethod('acquireLock');
    } catch (_) {
      
    }

    await _initSocket();
    sendPing();
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: tickInterval), (timer) {
      sendPing();
      _removePeer();
    });
  }
}


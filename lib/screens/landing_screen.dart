import 'package:flutter/material.dart';
import 'package:prox_chat/screens/proximity_screen.dart';
import 'package:prox_chat/services/chat_service.dart';
import 'package:prox_chat/services/discovery_service.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});
  
  @override
  State<StatefulWidget> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingScreen> {
  final _nickController = TextEditingController();
  @override
  Widget build(BuildContext context){
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[950],
        body: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.grey[900]!, Colors.black87],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Prox Chat',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Wpisz swój nick, aby rozpocząć rozmowy w pobliżu.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              SizedBox(height: 32),
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[850],
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black45,
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _nickController,
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Twój nick',
                        hintStyle: TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: Colors.grey[800],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                      ),
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () {
                          final username = _nickController.text.trim();
                          if (username.isEmpty) return;

                          final discoveryService = DiscoveryService(
                            username: username,
                            port: 5000,
                            chatPort: 5001,
                          );
                          discoveryService.start();

                          final chatService = ChatService(port: 5001);
                          chatService.start();
                          discoveryService.onPeerRemoved = (ip) async {
                            await chatService.deleteMessagesForIp(ip);
                          };

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ProximityScreen(
                                username: username,
                                discoveryService: discoveryService,
                                chatService: chatService,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Dołącz',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
}
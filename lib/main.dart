import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart'; // ✨ 제미나이 패키지 등장이요!

void main() {
  runApp(const YoungeunHealingApp());
}

class YoungeunHealingApp extends StatelessWidget {
  const YoungeunHealingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '영은이의 쉼터',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF9FB),
      ),
      home: const HealingChatScreen(),
    );
  }
}

class HealingChatScreen extends StatefulWidget {
  const HealingChatScreen({super.key});

  @override
  State<HealingChatScreen> createState() => _HealingChatScreenState();
}

class _HealingChatScreenState extends State<HealingChatScreen> {
  final TextEditingController _controller = TextEditingController();
  
  // 🚨 아까 Streamlit에 썼던 그 제미나이 API 키를 여기에 넣어줘! (따옴표 안에)
  final String apiKey = "AIzaSyAqE7hBAQ-2_cEEJ1XTJhFdwOfhOWiBqM0"; 
  
  late final GenerativeModel _model;
  late final ChatSession _chat;
  
  final List<Map<String, String>> _messages = [
    {"role": "assistant", "text": "안녕, 영은아! 오늘 하루는 어땠어? 무슨 이야기든 다 들어줄게. 🥰"}
  ];

  @override
  void initState() {
    super.initState();
    // 🧠 제미나이 모델 세팅! (똑똑하고 빠른 flash 모델)
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: apiKey,
      // 영은이를 위한 다정한 페르소나 주입!
      systemInstruction: Content.system("너는 '영은'이라는 사람을 세상에서 가장 아끼는 다정하고 따뜻한 조력자야. 영은이가 고민이나 일상을 말하면 무조건 공감해주고, 따뜻한 반말로 위로해줘. 이모티콘도 많이 써줘!"),
    );
    // 대화 기억력 ON!
    _chat = _model.startChat(); 
  }

  Future<void> _sendMessage() async {
    if (_controller.text.isEmpty) return;

    String userInput = _controller.text;

    setState(() {
      _messages.add({"role": "user", "text": userInput});
      _controller.clear();
    });

    try {
      // 제미나이에게 영은이의 메시지 전송!
      final response = await _chat.sendMessage(Content.text(userInput));
      final reply = response.text ?? "앗, 잠깐 멍때렸어! 다시 말해줄래? 🥲";

      setState(() {
        _messages.add({"role": "assistant", "text": reply});
      });
    } catch (e) {
      setState(() {
        _messages.add({"role": "assistant", "text": "앗! 잠깐 통신이 끊겼나 봐. 다시 한 번 말해줄래? 😭"});
        print("에러 내용: $e"); // 개발자인 너를 위해 터미널에 에러 남기기
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌸 영은이의 마음 쉼터 🌸', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFFCE4EC),
        foregroundColor: const Color(0xFF880E4F),
        elevation: 1,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["role"] == "user";
                
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFFFCE4EC) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
                      ],
                      border: Border.all(color: isUser ? const Color(0xFFF8BBD0) : const Color(0xFFE1BEE7)),
                    ),
                    child: Text(
                      msg["text"]!,
                      style: const TextStyle(fontSize: 16, color: Color(0xFF4A4A4A)),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 15.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "영은이의 마음을 적어줘...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                    onSubmitted: (value) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  backgroundColor: const Color(0xFFFF80AB),
                  elevation: 0,
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
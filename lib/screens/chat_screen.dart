import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/place_model.dart';
import '../core/theme.dart';

class ChatScreen extends StatefulWidget {
  final PlaceModel place;
  const ChatScreen({super.key, required this.place});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initGemini();
  }

  void _initGemini() {
    const String apiKey = 'AIzaSyCpA18rJIvhhUo2pKv1p6j3MB7fSYmZF8Q';

    _model = GenerativeModel(
      model: 'gemini-3.1-flash-lite', // Sudah menggunakan model terbaru
      apiKey: apiKey,
      // Mengunci AI agar tidak keluar karakter
      systemInstruction: Content.system(widget.place.systemPrompt),
    );

    _chatSession = _model.startChat();

    // Pesan pembuka dengan gaya bahasa klasik/sejarah
    setState(() {
      _messages.add({
        'role': 'model',
        'text':
            'Selamat datang. Saya ${widget.place.personaName}. Apa yang hendak Tuan/Puan sampaikan pada kesempatan ini?',
      });
    });
  }

  Future<void> _sendMessage() async {
    final String text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      final response = await _chatSession.sendMessage(Content.text(text));
      setState(() {
        _messages.add({
          'role': 'model',
          'text': response.text ?? 'Terdapat kendala dalam menyampaikan pesan.',
        });
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        // KITA TAMPILKAN ERROR ASLINYA KE LAYAR
        _messages.add({'role': 'model', 'text': '[SISTEM DETEKSI ERROR]\n$e'});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFFDFBF7,
      ), // Warna dasar kertas klasik/perkamen
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dialog Lintas Masa',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              widget.place.personaName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        backgroundColor:
            AppTheme.mataramGold, // Kembali ke warna emas kebesaran
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Pembatas Klasik di bagian atas
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: const BoxDecoration(
              color: AppTheme.darkIron,
              border: Border(
                bottom: BorderSide(color: AppTheme.mataramGold, width: 2),
              ),
            ),
            child: const Center(
              child: Text(
                '— Arsip Interaksi Pribadi —',
                style: TextStyle(
                  color: AppTheme.mataramGold,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(15),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUser = message['role'] == 'user';

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    decoration: BoxDecoration(
                      // User menggunakan warna emas, Tokoh AI menggunakan warna kertas tua
                      color: isUser
                          ? AppTheme.mataramGold
                          : const Color(0xFFF4EFE6),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(15),
                        topRight: const Radius.circular(15),
                        bottomLeft: Radius.circular(isUser ? 15 : 0),
                        bottomRight: Radius.circular(isUser ? 0 : 15),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      border: isUser
                          ? null
                          : Border.all(color: const Color(0xFFE0D8C3)),
                    ),
                    child: Text(
                      message['text']!,
                      style: TextStyle(
                        color: isUser
                            ? Colors.white
                            : const Color(
                                0xFF3E3222,
                              ), // Tinta cokelat tua untuk AI
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(10.0),
              child: Row(
                children: [
                  SizedBox(width: 15),
                  SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.mataramGold,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Menunggu balasan...',
                    style: TextStyle(
                      color: Color(0xFF8B7E66),
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

          // Area Input Teks
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: AppTheme.darkIron),
                      decoration: InputDecoration(
                        hintText: 'Tuliskan pesan Anda...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        filled: true,
                        fillColor: const Color(
                          0xFFF9F7F1,
                        ), // Sedikit krem agar tidak terlalu putih
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0D8C3),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0D8C3),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: const BorderSide(
                            color: AppTheme.mataramGold,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    backgroundColor: AppTheme.mataramGold,
                    radius: 24,
                    child: IconButton(
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

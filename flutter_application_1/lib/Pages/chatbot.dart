import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'profile.dart';
import 'calendar.dart';
import 'home_page.dart';

const String kBotName = 'ToDoBot2000';
const String _poeApiKey = String.fromEnvironment('POE_API_KEY');
const String _poeEndpoint = 'https://api.poe.com/v1/chat/completions';

const Color kCardGrey = Color(0xFF9E9E9E);
const Color kPanelGrey = Color(0xFFBDBDBD);
const Color kAccentGreen = Color(0xFF69F0AE);

class ChatMessage {
  final String text;
  final bool fromUser;
  final bool isError;

  const ChatMessage({
    required this.text,
    required this.fromUser,
    this.isError = false,
  });
}

class Chatbot extends StatefulWidget {
  const Chatbot({super.key});

  @override
  State<Chatbot> createState() => _ChatbotSpace();
}

class _ChatbotSpace extends State<Chatbot> {
  final int _currentIndex = 2;

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isSending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _messages.add(ChatMessage(text: text, fromUser: true));
      _isSending = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      final reply = await _askPoe();
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(text: reply, fromUser: false)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(
            text: "Couldn't reach $kBotName.\n$e",
            fromUser: false,
            isError: true,
          )));
    } finally {
      if (mounted) setState(() => _isSending = false);
      _scrollToBottom();
    }
  }

  Future<String> _askPoe() async {
    if (_poeApiKey.isEmpty) {
      throw Exception(
          'No API key set. Run with --dart-define=POE_API_KEY=your_key');
    }

    final history = _messages
        .where((m) => !m.isError)
        .map((m) => {
              'role': m.fromUser ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();

    final response = await http
        .post(
          Uri.parse(_poeEndpoint),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_poeApiKey',
          },
          body: jsonEncode({'model': kBotName, 'messages': history}),
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final content = data['choices']?[0]?['message']?['content'] as String?;
    return (content == null || content.trim().isEmpty)
        ? '(no reply)'
        : content.trim();
  }

  void _clearChat() {
    if (_isSending) return;
    setState(() => _messages.clear());
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              Expanded(child: _buildChatPanel()),
              const SizedBox(height: 16),
              _buildInputBar(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 100,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: kCardGrey,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundColor: kAccentGreen,
                    child: Icon(Icons.support_agent, color: Colors.black),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          kBotName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          _isSending ? 'typing...' : 'Online',
                          style: const TextStyle(
                              fontSize: 13, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Material(
              color: kCardGrey,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: _clearChat,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 44, color: Colors.black),
                    Text('New chat', style: TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatPanel() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: kPanelGrey,
        borderRadius: BorderRadius.circular(28),
      ),
      child: _messages.isEmpty && !_isSending
          ? const Center(
              child: Text(
                'No messages yet. Say hi to $kBotName!',
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isSending ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _messages.length) return _buildTypingBubble();
                return _buildBubble(_messages[i]);
              },
            ),
    );
  }

  Widget _buildBubble(ChatMessage m) {
    final bubbleColor = m.isError
        ? Colors.red.shade200
        : (m.fromUser ? kAccentGreen : kCardGrey);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment:
            m.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            m.fromUser ? 'You' : kBotName,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.7,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(m.fromUser ? 18 : 4),
                  bottomRight: Radius.circular(m.fromUser ? 4 : 18),
                ),
              ),
              child: SelectableText(
                m.text,
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: kCardGrey,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Colors.black54),
            ),
            SizedBox(width: 10),
            Text('$kBotName is typing...',
                style: TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: kCardGrey,
              borderRadius: BorderRadius.circular(28),
            ),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              decoration: const InputDecoration(
                hintText: 'Message $kBotName...',
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: _isSending ? kCardGrey : kAccentGreen,
          shape: const CircleBorder(),
          child: IconButton(
            iconSize: 26,
            padding: const EdgeInsets.all(12),
            icon: const Icon(Icons.send, color: Colors.black),
            onPressed: _isSending ? null : _sendMessage,
          ),
        ),
      ],
    );
  }

  Widget _buildNavBar() {
    return BottomAppBar(
      child: Container(
        height: 50,
        color: Colors.grey,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _navButton(0, Icons.assignment_turned_in, () => const Homepage()),
            _navButton(1, Icons.calendar_month, () => const CalendarPage()),
            _navButton(2, Icons.support_agent, () => const Chatbot()),
            _navButton(3, Icons.person, () => const Profilepage()),
          ],
        ),
      ),
    );
  }

  Widget _navButton(int index, IconData icon, Widget Function() pageBuilder) {
    return IconButton(
      icon: Icon(
        icon,
        color: _currentIndex == index ? Colors.white : Colors.black,
      ),
      onPressed: () {
        if (index == _currentIndex) return;
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                pageBuilder(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              final tween = Tween(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeInOut));
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      },
    );
  }
}

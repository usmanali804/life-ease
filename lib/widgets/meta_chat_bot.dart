// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class MetaChatBot extends StatefulWidget {
  const MetaChatBot({super.key});

  @override
  State<MetaChatBot> createState() => _MetaChatBotState();
}

class _MetaChatBotState extends State<MetaChatBot> {
  bool _isOpen = false;
  bool _isLoading = false;
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  final ScrollController _scrollController = ScrollController();
  // Use local Flask backend for chat API (now on port 5001)
  final String _apiBaseUrl = 'http://127.0.0.1:5001/api';

  // Generate a unique session ID for each user
  final String _sessionId = const Uuid().v4();

  // Track last tap time for debouncing
  DateTime? _lastTap;

  void _toggleChat() {
    setState(() {
      _isOpen = !_isOpen;
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    // Debounce check
    final now = DateTime.now();
    if (_lastTap != null &&
        now.difference(_lastTap!) < const Duration(seconds: 1)) {
      return;
    }
    _lastTap = now;

    setState(() {
      _isLoading = true;
      _messages.add({
        'role': 'user',
        'parts': [
          {'text': text}
        ],
      });
      _controller.clear();
    });

    try {
      // Only keep last 20 messages to match server-side limit
      if (_messages.length > 20) {
        _messages.removeRange(0, _messages.length - 20);
      }

      final response = await http.post(
        Uri.parse('$_apiBaseUrl/chat'),
        headers: {
          'Content-Type': 'application/json',
          'x-session-id': _sessionId,
        },
        body: jsonEncode({
          'message': text,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          setState(() {
            _messages.add({
              'role': 'model',
              'parts': [
                {'text': data['response']}
              ],
            });
          });
          _scrollToBottom();
        } else {
          throw Exception(data['message'] ?? 'Failed to get response');
        }
      } else {
        throw Exception('Server responded with status: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SizedBox(
        width: 320,
        height: _isOpen ? 450 : 56,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Chat Container
            if (_isOpen)
              Positioned(
                right: 0,
                bottom: 60,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 320,
                    height: 370,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        // Header
                        Material(
                          color: Colors.blue,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Meta ChatBot',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close,
                                      size: 20, color: Colors.white),
                                  onPressed: _toggleChat,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Messages
                        Expanded(
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(12),
                            itemCount: _messages.length,
                            itemBuilder: (_, index) {
                              final message = _messages[index];
                              final isUser = message['role'] == 'user';
                              final parts = (message['parts'] as List?)
                                      ?.firstOrNull?['text'] ??
                                  '';

                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Align(
                                  alignment: isUser
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                              0.7,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isUser
                                          ? Colors.blue[50]
                                          : Colors.grey[100],
                                      borderRadius: isUser
                                          ? const BorderRadius.only(
                                              topLeft: Radius.circular(12),
                                              topRight: Radius.circular(12),
                                              bottomLeft: Radius.circular(12),
                                            )
                                          : const BorderRadius.only(
                                              topLeft: Radius.circular(12),
                                              topRight: Radius.circular(12),
                                              bottomRight: Radius.circular(12),
                                            ),
                                    ),
                                    child: Text(
                                      parts.toString(),
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        // Input field
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: IgnorePointer(
                                  ignoring: _isLoading,
                                  child: TextField(
                                    controller: _controller,
                                    enabled: !_isLoading,
                                    decoration: InputDecoration(
                                      hintText: 'Type a message...',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: BorderSide.none,
                                      ),
                                      filled: true,
                                      fillColor: _isLoading
                                          ? Colors.grey[200]
                                          : Colors.white,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 16, vertical: 12),
                                      hintStyle: TextStyle(
                                        color: _isLoading
                                            ? Colors.grey[400]
                                            : null,
                                      ),
                                    ),
                                    maxLines: null,
                                    onSubmitted: (_) => _sendMessage(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IgnorePointer(
                                ignoring: _isLoading,
                                child: Opacity(
                                  opacity: _isLoading ? 0.7 : 1.0,
                                  child: CircleAvatar(
                                    radius: 20,
                                    backgroundColor: _isLoading
                                        ? Colors.grey[400]
                                        : Theme.of(context).primaryColor,
                                    child: IconButton(
                                      icon: _isLoading
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(Icons.send,
                                              size: 16, color: Colors.white),
                                      onPressed: _sendMessage,
                                      padding: EdgeInsets.zero,
                                    ),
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
              ),
            // Chat Button
            Positioned(
              right: 0,
              bottom: 0,
              child: FloatingActionButton(
                heroTag: 'meta_chat_fab',
                backgroundColor: Colors.blue,
                onPressed: _toggleChat,
                child: Icon(_isOpen ? Icons.close : Icons.chat),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

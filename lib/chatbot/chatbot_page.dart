// ignore_for_file: use_build_context_synchronously, deprecated_member_use, unused_element

import 'dart:async';
import 'dart:io';
import 'package:digital_krishi/notification/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../chatbot/agri_service.dart';
import '../services/log_service.dart';
import '../chatbot/speech_service.dart';

// import 'api_service.dart';

class ChatBotPage extends StatefulWidget {
  const ChatBotPage({super.key});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage>
    with TickerProviderStateMixin {
  final AgriService _service = AgriService();
  final SpeechService _speechService = SpeechService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final ImagePicker _picker = ImagePicker();
  final SupabaseClient _supabase = Supabase.instance.client;

  List<Map<String, dynamic>> messages = [];
  bool loading = false;
  bool listening = false;
  bool _offlineMode = false;
  bool _isOnline = true;
  String farmerName = "Unknown Farmer";

  String? currentSessionId;
  bool isLoadingHistory = true;

  File? pendingImage;

  // ✅ Auto-send timer for voice input
  Timer? _voiceAutoSendTimer;
  final Duration _autoSendDelay = const Duration(seconds: 2);

  final List<String> translationOptions = [
    "English",
    "Hindi",
    "Malayalam",
    "Hinglish",
    "Eng-Malayalam",
  ];

  // Animation controllers & animations
  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnimation;
  late final AnimationController _dotsController;
  late final Animation<double> _fadeAnimation;

  final Set<String> _processedEscalationIds = {};

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _queriesSub;

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(-0.4, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeAnimation = CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    );

    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _dotsController.repeat();

    _speechService.initSTT();
    _service.initializeOfflineMode();
    _checkInitialConnectivity();
    _startConnectivityMonitoring();

    _initializeChatSession().whenComplete(() {
      _listenToOfficerReplies();
    });
  }

  Future<void> _checkInitialConnectivity() async {
    final isConnected = await _service.connectivityService.checkConnectivity();
    if (mounted) {
      setState(() {
        _isOnline = isConnected;
      });
    }
  }

  void _startConnectivityMonitoring() {
    _service.connectivityService.startMonitoring((isConnected) {
      if (mounted && _isOnline != isConnected) {
        setState(() {
          _isOnline = isConnected;
        });

        final message = isConnected
            ? '🌐 Internet connected - Using AI assistant'
            : '📱 Internet lost - Switched to offline mode';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 2),
            backgroundColor: isConnected ? Colors.green : Colors.orange,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _dotsController.dispose();
    _controller.dispose();
    _scroll.dispose();
    _queriesSub?.cancel();
    _voiceAutoSendTimer?.cancel(); // ✅ Clean up timer
    _service.dispose();
    super.dispose();
  }

  void _toggleOfflineMode() {
    setState(() {
      _offlineMode = !_offlineMode;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _offlineMode
              ? '📱 Offline Mode Enabled - Using local knowledge base'
              : '🌐 Online Mode Enabled - Using AI assistant',
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: _offlineMode ? Colors.orange : Colors.green,
      ),
    );
  }

  // ============================================================================
  // SUPABASE CHAT SESSION & MESSAGES
  // ============================================================================

  Future<void> _initializeChatSession() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null || user.emailConfirmedAt == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                user == null
                    ? 'Please login to use chatbot'
                    : 'Please verify your email to use chatbot',
              ),
              duration: const Duration(seconds: 3),
            ),
          );

          if (user != null && user.emailConfirmedAt == null) {
            await _supabase.auth.signOut();
            Navigator.of(context).pushReplacementNamed('/login');
          }
        }
        setState(() => isLoadingHistory = false);
        return;
      }

      final userId = user.id;

      try {
        final profile = await _supabase
            .from('farmer_profiles')
            .select('name')
            .eq('id', userId)
            .maybeSingle();

        if (profile != null && profile['name'] != null) {
          farmerName = profile['name'];
        }
      } catch (e) {
        debugPrint('Error fetching farmer name: $e');
      }

      final existingSessions = await _supabase
          .from('chat_sessions')
          .select()
          .eq('user_id', userId)
          .eq('is_active', true)
          .order('last_activity', ascending: false)
          .limit(1);

      if (existingSessions.isNotEmpty) {
        currentSessionId = existingSessions[0]['id'];
        await _loadChatHistory();
      } else {
        final newSession = await _supabase
            .from('chat_sessions')
            .insert({
              'user_id': userId,
              'session_name':
                  'Chat Session ${DateTime.now().toString().substring(0, 16)}',
              'is_active': true,
              'total_messages': 0,
            })
            .select()
            .single();

        currentSessionId = newSession['id'];
      }

      setState(() => isLoadingHistory = false);
    } catch (e) {
      debugPrint('Error initializing chat session: $e');
      setState(() => isLoadingHistory = false);
    }
  }

  Future<void> _loadChatHistory() async {
    try {
      if (currentSessionId == null) return;

      final chatMessages = await _supabase
          .from('chat_messages')
          .select()
          .eq('session_id', currentSessionId!)
          .order('created_at', ascending: true);

      setState(() {
        messages = chatMessages.map((msg) {
          return {
            'from': msg['role'] == 'user'
                ? 'user'
                : (msg['role'] == 'officer' ? 'officer' : 'bot'),
            'msg': msg['content'],
            'image': null,
            'escalated': false,
            'message_id': msg['id'],
          };
        }).toList();
      });

      await _markExistingOfficerMessagesAsProcessed();
      _scrollDown();
    } catch (e) {
      debugPrint('Error loading chat history: $e');
    }
  }

  Future<void> _markExistingOfficerMessagesAsProcessed() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final escalations = await FirebaseFirestore.instance
          .collection("escalations")
          .where("userId", isEqualTo: userId)
          .get();

      debugPrint('Found ${escalations.docs.length} total escalations for user');

      for (var doc in escalations.docs) {
        final data = doc.data();
        final officerResponse = (data["officer_response"] as String?)?.trim();

        if (officerResponse == null || officerResponse.isEmpty) continue;

        final alreadyInChat = messages.any(
          (msg) => msg['from'] == 'officer' && msg['msg'] == officerResponse,
        );

        if (alreadyInChat) {
          _processedEscalationIds.add(doc.id);
          debugPrint(
            'Marked escalation ${doc.id} as processed (already in chat)',
          );
        }
      }

      debugPrint(
        'Total processed escalations: ${_processedEscalationIds.length}',
      );
    } catch (e) {
      debugPrint('Error marking existing officer messages: $e');
    }
  }

  Future<void> _saveChatMessage(String role, String content) async {
    try {
      if (currentSessionId == null) {
        await _initializeChatSession();
        if (currentSessionId == null) {
          debugPrint('Cannot save chat message – no active session.');
          return;
        }
      }

      final user = _supabase.auth.currentUser;
      if (user == null || user.emailConfirmedAt == null) return;
      final userId = user.id;

      await _supabase.from('chat_messages').insert({
        'session_id': currentSessionId,
        'user_id': userId,
        'role': role,
        'content': content,
        'language': 'Malayalam',
        'voice_input': listening,
      });

      await _supabase
          .from('chat_sessions')
          .update({
            'last_activity': DateTime.now().toIso8601String(),
            'total_messages': messages.length,
          })
          .eq('id', currentSessionId!);
    } catch (e) {
      debugPrint('Error saving chat message: $e');
    }
  }

  // ============================================================================
  // FIREBASE ESCALATION SYSTEM
  // ============================================================================

  void _listenToOfficerReplies() {
    final supaUserId = _supabase.auth.currentUser?.id;
    if (supaUserId == null) {
      debugPrint("No user ID, cannot listen to officer replies");
      return;
    }

    try {
      final query = FirebaseFirestore.instance
          .collection("escalations")
          .where("userId", isEqualTo: supaUserId)
          .where("status", isEqualTo: "resolved");

      _queriesSub?.cancel();

      debugPrint(
        "Starting to listen for officer replies for user: $supaUserId",
      );

      _queriesSub = query.snapshots().listen(
        (querySnapshot) async {
          debugPrint(
            "Received ${querySnapshot.docs.length} resolved escalations",
          );

          for (var doc in querySnapshot.docs) {
            final docId = doc.id;
            final data = doc.data();

            if (_processedEscalationIds.contains(docId)) {
              continue;
            }

            final String? officerReply = (data["officer_response"] as String?)
                ?.trim();

            if (officerReply == null || officerReply.isEmpty) {
              continue;
            }

            final alreadyExists = messages.any(
              (msg) => msg['from'] == 'officer' && msg['msg'] == officerReply,
            );

            if (alreadyExists) {
              _processedEscalationIds.add(docId);
              debugPrint(
                "Message already exists in chat, marking as processed: $docId",
              );
              continue;
            }

            _processedEscalationIds.add(docId);
            debugPrint("✅ NEW officer reply from escalation: $docId");

            if (mounted) {
              setState(() {
                messages.add({
                  "from": "officer",
                  "msg": officerReply,
                  "image": null,
                  "escalated": false,
                });
              });
            }

            await _saveNotification(officerReply);

            try {
              await NotificationService.showNotification(
                title: "Officer replied",
                body: officerReply,
              );
            } catch (e) {
              debugPrint("Notification Error: $e");
            }

            await _saveChatMessage('assistant', officerReply);
            _scrollDown();
          }
        },
        onError: (e) {
          debugPrint("Officer snapshot error: $e");
        },
      );
    } catch (e) {
      debugPrint("Listen setup error: $e");
    }
  }

  Future<void> _saveNotification(String message) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final String dateKey = DateTime.now().toIso8601String().split("T").first;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(dateKey)
          .collection('items')
          .add({
            "message": message,
            "timestamp": Timestamp.now(),
            "read": false,
            "type": "officer",
          });
    } catch (e) {
      debugPrint('Save notification error: $e');
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📋 Copied to clipboard'),
        duration: Duration(seconds: 1),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  List<Map<String, dynamic>> _lastThreeContext() {
    final ctx = <Map<String, dynamic>>[];
    for (int i = messages.length - 1; i >= 0 && ctx.length < 3; i--) {
      final m = messages[i];
      if (m["from"] == "user" || m["from"] == "bot") ctx.add(m);
    }
    return ctx;
  }

  Future<void> _send() async {
    final query = _controller.text.trim();
    if (query.isEmpty && pendingImage == null) return;

    setState(() {
      messages.add({
        "from": "user",
        "msg": query,
        "image": pendingImage,
        "escalated": false,
      });
      loading = true;
    });

    if (query.isNotEmpty) {
      await _saveChatMessage('user', query);
    }

    final last3 = _lastThreeContext();
    _controller.clear();
    final imageToSend = pendingImage;
    setState(() => pendingImage = null);

    _scrollDown();

    setState(() {
      messages.add({"from": "sys", "type": "typing"});
    });

    _slideController.forward();

    String ans;
    try {
      ans = await _service.sendMessage(
        query,
        imageFile: imageToSend,
        lastMessages: last3,
      );
    } catch (e) {
      ans = "⚠️ ERROR: $e";
    }

    _slideController.reverse();
    setState(() {
      messages.removeWhere((m) => m["from"] == "sys" && m["type"] == "typing");
      messages.add({
        "from": "bot",
        "msg": ans,
        "image": null,
        "escalated": false,
      });
      loading = false;
    });

    await _saveChatMessage('assistant', ans);
    _scrollDown();
  }

  Future<void> _pickGallery() async {
    final x = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (x != null) {
      setState(() => pendingImage = File(x.path));
      _scrollDown();
    }
  }

  Future<void> _pickCamera() async {
    final x = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
    );
    if (x != null) {
      setState(() => pendingImage = File(x.path));
      _scrollDown();
    }
  }

  // ✅ ENHANCED VOICE INPUT WITH AUTO-SEND
  void _toggleListening() async {
    if (!listening) {
      final initialized = await _speechService.initSTT();
      if (!initialized) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Speech not available")));
        return;
      }
      setState(() => listening = true);

      _speechService.listen((text) {
        setState(() {
          _controller.text = text;
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        });

        // ✅ Reset auto-send timer on each new speech input
        _voiceAutoSendTimer?.cancel();
        _voiceAutoSendTimer = Timer(_autoSendDelay, () {
          if (listening && _controller.text.trim().isNotEmpty) {
            _speechService.stopListening();
            setState(() => listening = false);
            _send(); // ✅ Auto-send after pause
          }
        });
      });
    } else {
      _voiceAutoSendTimer?.cancel();
      _speechService.stopListening();
      setState(() => listening = false);
    }
  }

  void _readAloud(String text) {
    _speechService.speak(text, langCode: "en-IN");
  }

  void _thumbsUp(int msgIndex) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Thanks for your feedback 💚")),
    );
  }

  // ✅ VOICE ESCALATION SUPPORT
  void _thumbsDown(int msgIndex) {
    showDialog(
      context: context,
      builder: (ctx) {
        final TextEditingController reasonCtrl = TextEditingController();
        bool isRecordingReason = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Escalation / Feedback"),
              titleTextStyle: const TextStyle(
                color: Color.fromARGB(255, 5, 150, 105),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Tell us why this answer is not helpful."),
                  const SizedBox(height: 10),
                  TextField(
                    controller: reasonCtrl,
                    decoration: InputDecoration(
                      hintText: "Reason",
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                          isRecordingReason ? Icons.mic : Icons.mic_none,
                          color: isRecordingReason
                              ? Colors.red
                              : const Color.fromARGB(255, 5, 150, 105),
                        ),
                        onPressed: () async {
                          if (!isRecordingReason) {
                            final initialized = await _speechService.initSTT();
                            if (!initialized) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Speech not available"),
                                ),
                              );
                              return;
                            }
                            setDialogState(() => isRecordingReason = true);

                            _speechService.listen((text) {
                              setDialogState(() {
                                reasonCtrl.text = text;
                                reasonCtrl
                                    .selection = TextSelection.fromPosition(
                                  TextPosition(offset: reasonCtrl.text.length),
                                );
                              });
                            });
                          } else {
                            _speechService.stopListening();
                            setDialogState(() => isRecordingReason = false);
                          }
                        },
                      ),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    if (isRecordingReason) {
                      _speechService.stopListening();
                    }
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: Color.fromARGB(255, 5, 150, 105)),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (isRecordingReason) {
                      _speechService.stopListening();
                    }
                    Navigator.pop(ctx);

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Submitting escalation..."),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }

                    try {
                      final botReply = messages[msgIndex]["msg"];
                      final userMessage =
                          (msgIndex > 0 &&
                              messages[msgIndex - 1]["from"] == "user")
                          ? messages[msgIndex - 1]["msg"]
                          : "Unknown";

                      final profile = await _getFarmerProfile();
                      final currentUser = _supabase.auth.currentUser;

                      if (currentUser == null) {
                        throw Exception("User not authenticated");
                      }

                      await FirebaseFirestore.instance
                          .collection("escalations")
                          .add({
                            "userId": currentUser.id,
                            "farmer_name": profile["name"] ?? "Unknown",
                            "farmer_phone": profile["contact_number"] ?? "N/A",
                            "farmer_district": profile["district"] ?? "N/A",
                            "farmer_state": profile["state"] ?? "N/A",
                            "user_message": userMessage,
                            "bot_reply": botReply,
                            "reason": reasonCtrl.text.trim(),
                            "timestamp": Timestamp.now(),
                            "status": "pending",
                            "userSatisfied": false,
                          });

                      if (mounted) {
                        setState(() {
                          messages[msgIndex]["escalated"] = true;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "✅ Escalation submitted successfully!",
                            ),
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 3),
                          ),
                        );
                      }
                      LogService.write("Escalation submitted successfully");

                      debugPrint("✅ Escalation submitted successfully");
                    } catch (e) {
                      debugPrint("❌ Error submitting escalation: $e");
                      LogService.write("ERROR submitting escalation: $e");

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Failed to submit: ${e.toString()}"),
                            backgroundColor: Colors.red,
                            duration: const Duration(seconds: 4),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 5, 150, 105),
                  ),
                  child: const Text(
                    "Escalate",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _translateInPlace(int index) async {
    final original = messages[index]["msg"] as String? ?? "";
    if (original.isEmpty) return;

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return ListView(
          shrinkWrap: true,
          children: translationOptions.map((lang) {
            return ListTile(
              title: Text("Translate to $lang"),
              onTap: () async {
                Navigator.pop(ctx);

                setState(
                  () => messages[index]["msg"] = "⏳ Translating to $lang...",
                );

                String translated;
                try {
                  translated = await _service.translateText(original, lang);
                } catch (_) {
                  translated = await _service.sendMessage(
                    "Translate this to $lang. Only translation:\n$original",
                  );
                }

                setState(() {
                  messages[index]["msg"] = translated;
                });

                _scrollDown();
              },
            );
          }).toList(),
        );
      },
    );
  }

  Future<Map<String, dynamic>> _getFarmerProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      debugPrint("❌ No user found in _getFarmerProfile");
      return {};
    }

    try {
      final data = await Supabase.instance.client
          .from('farmer_profiles')
          .select()
          .eq('id', user.id)
          .single();

      debugPrint("✅ Farmer profile fetched: ${data['name']}");
      return data;
    } catch (e) {
      debugPrint("❌ Error fetching farmer profile: $e");
      return {};
    }
  }

  Widget _botIcons(int index, String text) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.thumb_up_alt_outlined, size: 20),
          onPressed: () => _thumbsUp(index),
        ),
        IconButton(
          icon: const Icon(Icons.thumb_down_alt_outlined, size: 20),
          onPressed: () => _thumbsDown(index),
        ),
        IconButton(
          icon: const Icon(Icons.volume_up, size: 20),
          onPressed: () => _readAloud(text),
        ),
        IconButton(
          icon: const Icon(Icons.translate, size: 20),
          onPressed: () => _translateInPlace(index),
        ),
      ],
    );
  }

  Widget _typingIndicatorWidget() {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xffE9F8E4),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 6),
                _bouncingDots(),
                const SizedBox(width: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bouncingDots() {
    return AnimatedBuilder(
      animation: _dotsController,
      builder: (context, child) {
        final t = _dotsController.value;
        double phase(int i) {
          final p = (t + i * 0.2) % 1.0;
          return (p < 0.5) ? (p * 2) : (1 - (p - 0.5) * 2);
        }

        Widget dot(double scale) {
          return Container(
            width: 6 + 6 * scale,
            height: 6 + 6 * scale,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(6),
            ),
          );
        }

        return Row(children: [dot(phase(0)), dot(phase(1)), dot(phase(2))]);
      },
    );
  }

  // ✅ ENHANCED BUBBLE WITH LONG-PRESS TO COPY
  Widget _bubble(Map<String, dynamic> msg, int index) {
    if (msg["from"] == "sys" && msg["type"] == "typing") {
      return _typingIndicatorWidget();
    }

    final isUser = msg["from"] == "user";
    final isOfficer = msg["from"] == "officer";
    final hasImage = msg["image"] != null && msg["image"] is File;
    final escalated = msg["escalated"] == true;
    final messageText = msg["msg"] ?? "";

    Color bubbleColor = isUser
        ? const Color.fromARGB(255, 5, 150, 105)
        : (isOfficer ? const Color(0xffd9eaff) : const Color(0xffE9F8E4));

    Color textColor = isUser
        ? Colors.white
        : (isOfficer ? Colors.blue.shade900 : Colors.black);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          GestureDetector(
            // ✅ Long press to copy text
            onLongPress: () {
              if (messageText.isNotEmpty && !hasImage) {
                _copyToClipboard(messageText);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.symmetric(vertical: 6),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: escalated
                    ? [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.15),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(msg["image"], fit: BoxFit.cover),
                    )
                  : Text(
                      messageText,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 15,
                        fontWeight: isOfficer
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
            ),
          ),
          if (!isUser && !isOfficer)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: _botIcons(index, messageText),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sendEnabled =
        _controller.text.trim().isNotEmpty || pendingImage != null;

    return Scaffold(
      backgroundColor: const Color(0xffF3FFF0),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 5, 150, 105),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Digital Krishi Chatbot",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          // Connection status indicator
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                Icon(
                  _isOnline ? Icons.wifi : Icons.wifi_off,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          // Mode badge
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _isOnline ? Colors.green.shade700 : Colors.orange,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _isOnline ? 'ONLINE' : 'OFFLINE',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
      body: isLoadingHistory
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Connection status banner
                if (!_isOnline)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    color: Colors.orange.shade100,
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: Colors.orange.shade800,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Working in offline mode - Limited features available',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: messages.length,
                    itemBuilder: (c, i) => _bubble(messages[i], i),
                  ),
                ),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                if (pendingImage != null)
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _isOnline ? Colors.green : Colors.orange,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            pendingImage!,
                            width: 90,
                            height: 70,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Image ready to send",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              if (!_isOnline)
                                Text(
                                  "⚠️ Requires internet connection",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.orange.shade800,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => pendingImage = null),
                        ),
                      ],
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  color: Colors.white,
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.photo,
                          color: _isOnline
                              ? const Color.fromARGB(255, 5, 150, 105)
                              : Colors.grey,
                        ),
                        onPressed: _isOnline
                            ? _pickGallery
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Image analysis requires internet connection',
                                    ),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.camera_alt,
                          color: _isOnline
                              ? const Color.fromARGB(255, 5, 150, 105)
                              : Colors.grey,
                        ),
                        onPressed: _isOnline
                            ? _pickCamera
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Image analysis requires internet connection',
                                    ),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xfff6fff6),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: TextField(
                            controller: _controller,
                            decoration: InputDecoration(
                              hintText: _isOnline
                                  ? "Ask something..."
                                  : "Ask something (offline)...",
                              border: InputBorder.none,
                            ),
                            minLines: 1,
                            maxLines: 4,
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _toggleListening,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: listening
                                ? Colors.green
                                : Colors.transparent,
                          ),
                          child: Icon(
                            listening ? Icons.mic : Icons.mic_none,
                            color: const Color.fromARGB(255, 5, 150, 105),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        icon: Icon(
                          Icons.send,
                          color: sendEnabled
                              ? const Color.fromARGB(255, 5, 150, 105)
                              : Colors.grey,
                        ),
                        onPressed: sendEnabled ? _send : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

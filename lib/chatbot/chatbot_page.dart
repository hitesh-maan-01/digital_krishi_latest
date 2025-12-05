// ignore_for_file: depend_on_referenced_packages, use_build_context_synchronously, deprecated_member_use, unused_local_variable, unused_element

import 'dart:async';
import 'dart:io';
import 'package:digital_krishi/notification/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../chatbot/agri_service.dart';
import '../chatbot/speech_service.dart';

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
  String? currentSessionId;
  bool isLoadingHistory = true;

  File? pendingImage;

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

  // ---------- NEW: keep track of processed Firestore doc IDs to avoid duplicates
  final Set<String> _processedOfficerDocIds = {};

  // Firestore subscription so we can cancel if needed (optional)
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _queriesSub;

  @override
  void initState() {
    super.initState();

    // initialize animations FIRST (so UI/typing indicator can use them immediately)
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

    // Initialize chat session first, then start listening to Firestore
    // so we have a valid supabase user id and session id available.
    _initializeChatSession().whenComplete(() {
      _listenToOfficerReplies();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _dotsController.dispose();
    _controller.dispose();
    _scroll.dispose();
    _queriesSub?.cancel();
    super.dispose();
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

          // Sign out unverified user and redirect
          if (user != null && user.emailConfirmedAt == null) {
            await _supabase.auth.signOut();
            Navigator.of(context).pushReplacementNamed('/login');
          }
        }
        setState(() => isLoadingHistory = false);
        return;
      }

      final userId = user.id;

      // Get or create active session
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
        // Create new session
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
          };
        }).toList();
      });

      _scrollDown();
    } catch (e) {
      debugPrint('Error loading chat history: $e');
    }
  }

  Future<void> _saveChatMessage(String role, String content) async {
    try {
      if (currentSessionId == null) {
        // Try to initialize session before saving
        await _initializeChatSession();
        if (currentSessionId == null) {
          // still null: cannot save to supabase
          debugPrint('Cannot save chat message — no active session.');
          return;
        }
      }

      final user = _supabase.auth.currentUser;
      if (user == null || user.emailConfirmedAt == null) return;
      final userId = user.id;

      await _supabase.from('chat_messages').insert({
        'session_id': currentSessionId,
        'user_id': userId,
        'role': role, // e.g., 'user', 'assistant', 'officer'
        'content': content,
        'language': 'Malayalam',
        'voice_input': listening,
      });

      // Update session activity and message count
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
  // FIREBASE ESCALATION SYSTEM (UPDATED)
  // ============================================================================

  void _listenToOfficerReplies() {
    // Use Supabase user id if available, else fallback to legacy constant
    final supaUserId = _supabase.auth.currentUser?.id ?? "FARMER_USER_ID";

    try {
      // FIXED: Listen to 'escalations' collection instead of 'queries'
      final query = FirebaseFirestore.instance
          .collection("escalations")
          .where("userId", isEqualTo: supaUserId)
          .where(
            "status",
            isEqualTo: "resolved",
          ); // Only get resolved escalations

      // Cancel previous subscription if any
      _queriesSub?.cancel();
      _queriesSub = query.snapshots().listen(
        (querySnapshot) async {
          for (var doc in querySnapshot.docs) {
            // De-duplicate by Firestore document id
            if (_processedOfficerDocIds.contains(doc.id)) continue;

            final data = doc.data();
            // FIXED: Use 'officer_response' field instead of 'response'
            final String? officerReply = (data["officer_response"] as String?)
                ?.trim();
            final String? status = data["status"] as String?;

            // If no reply text, skip but mark processed so we don't loop forever
            if (officerReply == null || officerReply.isEmpty) {
              _processedOfficerDocIds.add(doc.id);
              continue;
            }

            // Mark as processed (prevents duplicates on subsequent snapshots)
            _processedOfficerDocIds.add(doc.id);

            // Add to UI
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

            // Save notification to Firestore (existing function)
            await _saveNotification(officerReply);

            // Show platform notification (local notification)
            try {
              NotificationService.showNotification(
                title: "Officer replied",
                body: officerReply,
              );
            } catch (e) {
              debugPrint('Error showing local notification: $e');
            }

            // Save officer reply to Supabase chat storage
            try {
              // ensure session exists before saving
              if (currentSessionId == null) {
                await _initializeChatSession();
              }
              await _saveChatMessage('officer', officerReply);
            } catch (e) {
              debugPrint('Error saving officer reply to Supabase: $e');
            }

            _scrollDown();
          }
        },
        onError: (err) {
          debugPrint('Error listening to officer replies: $err');
        },
      );
    } catch (e) {
      debugPrint('listenToOfficerReplies error: $e');
    }
  }

  // CHANGE 1: Update _saveNotification to save under user's subcollection
  Future<void> _saveNotification(String message) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      // Save to user's subcollection instead of root collection
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userId)
          .collection("notifications")
          .add({
            "message": message,
            "timestamp": Timestamp.now(),
            "read": false,
          });
    } catch (e) {
      debugPrint('Error saving notification to Firestore: $e');
    }
  }

  // ============================================================================
  // CORE CHAT FUNCTIONS
  // ============================================================================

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

    // Add user message to UI
    setState(() {
      messages.add({
        "from": "user",
        "msg": query,
        "image": pendingImage,
        "escalated": false,
      });
      loading = true;
    });

    // Save user message to Supabase
    if (query.isNotEmpty) {
      await _saveChatMessage('user', query);
    }

    final last3 = _lastThreeContext();
    _controller.clear();
    final imageToSend = pendingImage;
    setState(() => pendingImage = null);

    _scrollDown();

    // Show typing indicator (add system typing message)
    setState(() {
      messages.add({"from": "sys", "type": "typing"});
    });

    // start typing animation
    _slideController.forward();

    // Call API
    String ans;
    try {
      ans = await _service.sendMessage(
        query,
        imageFile: imageToSend,
        lastMessages: last3,
      );
    } catch (e) {
      ans = "⚠ ERROR: $e";
    }

    // Remove typing indicator and add bot message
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

    // Save bot message to Supabase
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
      });
    } else {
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

  // FIREBASE ESCALATION (UNCHANGED)
  void _thumbsDown(int msgIndex) {
    showDialog(
      context: context,
      builder: (ctx) {
        final TextEditingController reasonCtrl = TextEditingController();
        return AlertDialog(
          title: const Text("Escalation / Feedback"),
          titleTextStyle: TextStyle(color: Color.fromARGB(255, 5, 150, 105)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Tell us why this answer is not helpful."),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(hintText: "Reason"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                "Cancel",
                style: TextStyle(color: Color.fromARGB(255, 5, 150, 105)),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);

                final botReply = messages[msgIndex]["msg"];
                final userMessage =
                    (msgIndex > 0 && messages[msgIndex - 1]["from"] == "user")
                    ? messages[msgIndex - 1]["msg"]
                    : "Unknown";

                await FirebaseFirestore.instance.collection("escalations").add({
                  "userId":
                      _supabase.auth.currentUser?.id ??
                      "FARMER_USER_ID", // ADD THIS
                  "user_message": userMessage,
                  "bot_reply": botReply,
                  "reason": reasonCtrl.text.trim(),
                  "timestamp": Timestamp.now(),
                  "status": "pending",
                  "userSatisfied": false,
                });

                setState(() => messages[msgIndex]["escalated"] = true);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Escalation submitted.")),
                  snackBarAnimationStyle: AnimationStyle(
                    curve: FlippedCurve(Curves.bounceIn),
                  ),
                );
              },
              child: const Text(
                "Escalate",
                style: TextStyle(color: Color.fromARGB(255, 33, 139, 75)),
              ),
            ),
          ],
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

                final old = messages[index]["msg"];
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

  Widget _bubble(Map<String, dynamic> msg, int index) {
    // Handle system typing message explicitly
    if (msg["from"] == "sys" && msg["type"] == "typing") {
      return _typingIndicatorWidget();
    }

    final isUser = msg["from"] == "user";
    final isOfficer = msg["from"] == "officer";
    final hasImage = msg["image"] != null && msg["image"] is File;
    final escalated = msg["escalated"] == true;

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
          Container(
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
                    msg["msg"] ?? "",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: isOfficer
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
          ),
          if (!isUser && !isOfficer)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: _botIcons(index, msg["msg"] ?? ""),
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
      ),
      body: isLoadingHistory
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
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
                        const Expanded(child: Text("Image ready to send")),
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
                        icon: const Icon(
                          Icons.photo,
                          color: Color.fromARGB(255, 5, 150, 105),
                        ),
                        onPressed: _pickGallery,
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.camera_alt,
                          color: Color.fromARGB(255, 5, 150, 105),
                        ),
                        onPressed: _pickCamera,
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
                            decoration: const InputDecoration(
                              hintText: "Ask something…",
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

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';
import '../services/ai_service.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final List<String>? quickReplies;
  ChatMessage({required this.text, required this.isUser, this.quickReplies});
}

class ChatbotScreen extends StatefulWidget {
  final UserModel user;
  const ChatbotScreen({super.key, required this.user});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _msgs = [];
  bool _typing = false;
  bool _isHindi = false; // Language toggle

  @override
  void initState() {
    super.initState();
    _addBot(
      _isHindi
          ? 'नमस्कार ${widget.user.name} जी! 🙏\n\nमैं CivicEye AI Assistant हूँ। आप मुझसे पूछ सकते हैं:\n• शिकायत कैसे दर्ज करें\n• केस का स्टेटस\n• कोई भी नागरिक समस्या'
          : 'Namaskar ${widget.user.name} ji! 🙏\n\nMain CivicEye AI Assistant hoon. Aap pooch sakte hain:\n• Complaint kaise file karein\n• Case ka status check karein\n• Koi bhi civic problem report karein',
      quickReplies: _isHindi
          ? ['शिकायत दर्ज करें', 'स्टेटस देखें', 'पानी की समस्या', 'सड़क की समस्या']
          : ['File Complaint', 'Check Status', 'Paani Problem', 'Sadak Problem'],
    );
  }

  void _addBot(String text, {List<String>? quickReplies}) {
    setState(() => _msgs.add(ChatMessage(text: text, isUser: false, quickReplies: quickReplies)));
    _scrollDown();
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty || _typing) return;
    _ctrl.clear();
    setState(() {
      _msgs.add(ChatMessage(text: text, isUser: true));
      _typing = true;
    });
    _scrollDown();

    await Future.delayed(const Duration(milliseconds: 600));
    final reply = AiService.chatbotReplySync(text, widget.user.name, widget.user.role, _isHindi);
    if (!mounted) return;

    final qr = _getQuickReplies(text);
    setState(() { _typing = false; });
    _addBot(reply, quickReplies: qr);
  }

  List<String> _getQuickReplies(String msg) {
    final lower = msg.toLowerCase();
    if (lower.contains('complaint') || lower.contains('file') || lower.contains('shikayat')) {
      return _isHindi ? ['सड़क', 'पानी', 'बिजली', 'कूड़ा'] : ['Road', 'Paani', 'Bijli', 'Garbage'];
    }
    if (lower.contains('road') || lower.contains('sadak') || lower.contains('सड़क')) {
      return _isHindi ? ['शिकायत दर्ज करें', 'स्टेटस देखें'] : ['File Complaint', 'Check Status'];
    }
    return _isHindi
        ? ['शिकायत दर्ज करें', 'स्टेटस देखें', 'मदद']
        : ['File Complaint', 'Check Status', 'Help'];
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _toggleLanguage() {
    setState(() {
      _isHindi = !_isHindi;
      _msgs.clear();
    });
    _addBot(
      _isHindi
          ? 'भाषा बदली! अब हिंदी में बात करते हैं। 🇮🇳\n\nकैसे मदद करूँ?'
          : 'Language changed! Ab Hinglish mein baat karte hain. 😊\n\nKya madad chahiye?',
      quickReplies: _isHindi
          ? ['शिकायत दर्ज करें', 'स्टेटस देखें', 'पानी', 'सड़क']
          : ['File Complaint', 'Status Check', 'Paani', 'Sadak'],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.grey), onPressed: () => Navigator.pop(context)),
        title: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.purple.withOpacity(0.2), border: Border.all(color: AppColors.purple.withOpacity(0.5))),
            child: const Center(child: Text('🤖', style: TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('CivicEye AI', style: GoogleFonts.nunito(color: AppColors.white, fontWeight: FontWeight.w800, fontSize: 15)),
            Row(children: [
              Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Text('Online • Smart AI', style: GoogleFonts.nunito(color: AppColors.success, fontSize: 10)),
            ]),
          ]),
        ]),
        actions: [
          // Language Toggle
          GestureDetector(
            onTap: _toggleLanguage,
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _isHindi ? AppColors.warning.withOpacity(0.15) : AppColors.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _isHindi ? AppColors.warning.withOpacity(0.5) : AppColors.accent.withOpacity(0.5)),
              ),
              child: Text(
                _isHindi ? '🇮🇳 हिंदी' : '🇬🇧 Eng',
                style: GoogleFonts.nunito(color: _isHindi ? AppColors.warning : AppColors.accent, fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
        elevation: 0,
      ),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
            itemCount: _msgs.length + (_typing ? 1 : 0),
            itemBuilder: (_, i) {
              if (_typing && i == _msgs.length) return _typingBubble();
              final msg = _msgs[i];
              return Column(children: [
                _bubble(msg),
                if (!msg.isUser && msg.quickReplies != null && i == _msgs.length - 1)
                  _quickRepliesRow(msg.quickReplies!),
              ]);
            },
          ),
        ),
        _buildInput(),
      ]),
    );
  }

  Widget _bubble(ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: msg.isUser ? AppColors.primary : AppColors.card,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(msg.isUser ? 18 : 4),
            bottomRight: Radius.circular(msg.isUser ? 4 : 18),
          ),
          border: msg.isUser ? null : Border.all(color: AppColors.border),
        ),
        child: Text(msg.text, style: GoogleFonts.nunito(color: AppColors.white, fontSize: 13.5, height: 1.5)),
      ),
    );
  }

  Widget _quickRepliesRow(List<String> replies) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: SizedBox(
        height: 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: replies.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => _send(replies[i]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.purple.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.purple.withOpacity(0.5)),
              ),
              child: Text(replies[i], style: GoogleFonts.nunito(color: AppColors.purple, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _typingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomRight: Radius.circular(18), bottomLeft: Radius.circular(4)),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('AI soch raha hai', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 11)),
          const SizedBox(width: 8),
          const SizedBox(width: 30, child: _DotsLoader()),
        ]),
      ),
    );
  }

  Widget _buildInput() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: Row(children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _ctrl,
                style: GoogleFonts.nunito(color: AppColors.white, fontSize: 14),
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                decoration: InputDecoration(
                  hintText: _isHindi ? 'कुछ भी पूछें...' : 'Kuch bhi poochho...',
                  hintStyle: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  isDense: true,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _send(_ctrl.text),
            child: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.primary, AppColors.accent], begin: Alignment.topLeft, end: Alignment.bottomRight),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }
}

class _DotsLoader extends StatefulWidget {
  const _DotsLoader();

  @override
  State<_DotsLoader> createState() => _DotsLoaderState();
}

class _DotsLoaderState extends State<_DotsLoader> with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        return Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(3, (i) {
          final delay = i / 3;
          final t = ((_anim.value - delay) % 1.0).abs();
          final opacity = t < 0.5 ? t * 2 : (1 - t) * 2;
          return Opacity(opacity: opacity.clamp(0.2, 1.0), child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.grey, shape: BoxShape.circle)));
        }));
      },
    );
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }
}

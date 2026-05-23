import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/conversation.dart';
import '../models/message.dart';
import '../models/user.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import '../widgets/avatar.dart';
import '../widgets/catch_up_banner.dart';
import '../widgets/composer.dart';
import '../widgets/message_bubble.dart';
import '../widgets/presence_dot.dart';
import 'memory_sheet.dart';

class ChatDetailScreen extends StatefulWidget {
  final String conversationId;
  const ChatDetailScreen({super.key, required this.conversationId});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final ScrollController _scroll = ScrollController();
  bool _bannerDismissed = false;
  int _unreadOnOpen = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = context.read<AppState>();
      final convo = app.conversations.firstWhere(
        (c) => c.id == widget.conversationId,
        orElse: () => app.conversations.first,
      );
      _unreadOnOpen = convo.unread;
      _jumpToBottom();
      app.markRead(widget.conversationId);
    });
  }

  void _jumpToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
  }

  void _animateToBottom() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _catchUp(Conversation convo) {
    final app = context.read<AppState>();
    // Take the last few messages, draft a fake Pulse summary, and append it
    // as a Pulse message. A real implementation would call the AI here.
    final recent = convo.messages.reversed.take(8).toList().reversed.toList();
    final highlights = recent
        .where((m) => !m.isAi && m.text.length < 90)
        .map((m) {
      final who = m.authorId == app.me.id ? 'you' : app.userById(m.authorId).name;
      return '$who: ${m.text}';
    }).take(4).join('\n');
    final body = highlights.isEmpty
        ? 'nothing important — just hellos and emoji.'
        : 'quick catch up:\n$highlights';
    convo.messages.add(Message(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      authorId: app.pulse.id,
      text: body,
      sentAt: DateTime.now(),
      isAi: true,
    ));
    setState(() => _bannerDismissed = true);
    app.notifyListenersPublic();
    WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());
  }

  void _openMemory() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MemorySheet(conversationId: widget.conversationId),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);
    final convo = app.conversations.firstWhere(
      (c) => c.id == widget.conversationId,
      orElse: () => app.conversations.first,
    );

    final otherId = convo.participantIds.firstWhere(
      (id) => id != app.me.id && id != app.pulse.id,
      orElse: () => app.pulse.id,
    );
    final other = app.userById(otherId);
    final title = convo.isGroup ? (convo.groupName ?? 'group') : other.name;
    final avatarId = convo.isGroup
        ? (convo.groupAvatarId ?? other.avatarId)
        : other.avatarId;

    final subtitle = convo.isGroup
        ? '${convo.participantIds.where((id) => id != app.pulse.id).length} people · pulse is here'
        : (other.presence == Presence.online
            ? 'online'
            : (other.status ?? ''));

    final pinnedCount =
        convo.messages.where((m) => m.pinned).length;

    final showBanner = !_bannerDismissed && _unreadOnOpen >= 3;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AvatarView(avatarId: avatarId, size: 34),
                if (!convo.isGroup && other.presence != Presence.offline)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: PresenceDot(presence: other.presence, size: 11),
                  ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Memory',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  pinnedCount > 0
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  color: pinnedCount > 0 ? AppPalette.decision : null,
                ),
                if (pinnedCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4.5, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppPalette.decision,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$pinnedCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _openMemory,
          ),
          IconButton(
            tooltip: 'info',
            icon: const Icon(Icons.more_horiz_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          if (showBanner)
            CatchUpBanner(
              unreadCount: _unreadOnOpen,
              onCatchMeUp: () => _catchUp(convo),
              onDismiss: () => setState(() => _bannerDismissed = true),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
              itemCount: convo.messages.length,
              itemBuilder: (context, i) {
                final m = convo.messages[i];
                final prev = i > 0 ? convo.messages[i - 1] : null;
                final showTimeGap = prev == null ||
                    m.sentAt.difference(prev.sentAt).inMinutes >= 10;

                final fromMe = m.authorId == app.me.id;
                final author = app.userById(m.authorId);
                final isLastOutgoing = fromMe &&
                    convo.messages.lastIndexWhere(
                            (x) => x.authorId == app.me.id) ==
                        i;

                return Column(
                  crossAxisAlignment: fromMe
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    if (showTimeGap)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Center(
                          child: Text(
                            _stamp(m.sentAt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppPalette.inkLight,
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: MessageBubble(
                        message: m,
                        fromMe: fromMe,
                        authorName:
                            convo.isGroup && !fromMe ? author.name : null,
                        authorAvatarId:
                            convo.isGroup ? author.avatarId : null,
                        showAvatar: convo.isGroup,
                        showRead: app.readReceipts &&
                            isLastOutgoing &&
                            !convo.isGroup,
                        onReact: (r) =>
                            context.read<AppState>().toggleReaction(m, r),
                        onTogglePin: () =>
                            context.read<AppState>().togglePin(m),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Composer(
            onSend: (text) {
              _handleSend(context, convo, text);
              WidgetsBinding.instance
                  .addPostFrameCallback((_) => _animateToBottom());
            },
            onSlashCommand: (cmd) => _handleSlash(context, convo, cmd),
            hint: convo.isGroup
                ? 'message ${convo.groupName ?? "group"}'
                : 'message $title',
          ),
        ],
      ),
    );
  }

  void _handleSend(BuildContext context, Conversation convo, String text) {
    final app = context.read<AppState>();
    // If it starts with `/`, route to slash handler.
    if (text.trim().startsWith('/')) {
      final cmd = text.trim();
      _handleSlash(context, convo, cmd);
      return;
    }
    app.sendMessage(convo.id, text);
  }

  void _handleSlash(BuildContext context, Conversation convo, String cmd) {
    final app = context.read<AppState>();
    final lower = cmd.trim().toLowerCase();
    String reply;
    if (lower.startsWith('/summarize') || lower.startsWith('/catchup')) {
      _catchUp(convo);
      return;
    } else if (lower.startsWith('/find')) {
      final q = cmd.trim().substring('/find'.length).trim();
      reply = q.isEmpty
          ? 'tell me what to look for, e.g. "/find rollback plan".'
          : 'searching for "$q"… (real search would surface matching messages and pages here).';
    } else if (lower.startsWith('/remind')) {
      final body = cmd.trim().substring('/remind'.length).trim();
      reply = body.isEmpty
          ? 'tell me what to remind you about, e.g. "/remind me to deploy at 5pm".'
          : 'reminder set: $body';
    } else if (lower.startsWith('/decide')) {
      final body = cmd.trim().substring('/decide'.length).trim();
      if (body.isEmpty) {
        reply = 'tell me the decision, e.g. "/decide we ship on friday".';
      } else {
        final m = Message(
          id: 'm_${DateTime.now().microsecondsSinceEpoch}',
          authorId: app.me.id,
          text: body,
          sentAt: DateTime.now(),
          pinned: true,
        );
        convo.messages.add(m);
        app.notifyListenersPublic();
        WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());
        return;
      }
    } else {
      reply = 'try /summarize, /find …, /remind …, or /decide …';
    }
    convo.messages.add(Message(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      authorId: app.pulse.id,
      text: reply,
      sentAt: DateTime.now(),
      isAi: true,
    ));
    app.notifyListenersPublic();
    WidgetsBinding.instance.addPostFrameCallback((_) => _animateToBottom());
  }

  String _stamp(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    if (diff == 0) return 'today · $hh:$mm';
    if (diff == 1) return 'yesterday · $hh:$mm';
    return '${t.month}/${t.day} · $hh:$mm';
  }
}

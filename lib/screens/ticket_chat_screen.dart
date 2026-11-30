import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../core/image_utils.dart';
import '../models/attachment_draft.dart';
import '../models/comment.dart';
import '../models/ticket.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/ticket_provider.dart';
import '../services/chat_service.dart';
import '../widgets/status_badge.dart';

/// 09 - Discussion du ticket (chat)
class TicketChatScreen extends StatefulWidget {
  final String ticketId;
  const TicketChatScreen({super.key, required this.ticketId});

  @override
  State<TicketChatScreen> createState() => _TicketChatScreenState();
}

class _TicketChatScreenState extends State<TicketChatScreen> {
  final _textCtrl = TextEditingController();
  final _scroll = ScrollController();
  late final Stream<List<Comment>> _stream =
      ChatService.stream(widget.ticketId);
  bool _uploading = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _scrollToBottom() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0, // la liste est inversée : 0 = dernier message
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendText(AppUser? user) async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty || user == null) return;
    final ticket = context.read<TicketProvider>().byId(widget.ticketId);
    _textCtrl.clear();
    try {
      await ChatService.sendText(
        ticketId: widget.ticketId,
        user: user,
        text: text,
        ticket: ticket,
      );
      _scrollToBottom();
    } catch (_) {
      _textCtrl.text = text;
      _toast('Message non envoyé. Vérifiez les règles Firestore.');
    }
  }

  Future<void> _attach(AppUser? user) async {
    if (user == null) return;
    final ticket = context.read<TicketProvider>().byId(widget.ticketId);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'gif', 'webp', 'pdf'],
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final f = result.files.first;
      var bytes = f.bytes;
      if (bytes == null) {
        _toast('Impossible de lire "${f.name}".');
        return;
      }
      var name = f.name;
      final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
      final isImage = const ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);

      setState(() => _uploading = true);

      if (bytes.length > kMaxAttachmentBytes) {
        if (!isImage) {
          _toast('"$name" dépasse 500 Ko (les PDF ne sont pas compressés).');
          return;
        }
        final compressed = await compute(compressImage, bytes);
        if (compressed == null) {
          _toast('Impossible de compresser "$name" sous 500 Ko.');
          return;
        }
        bytes = compressed;
        name = '${name.substring(0, name.lastIndexOf('.'))}.jpg';
      }

            await ChatService.sendFile(
        ticketId: widget.ticketId,
        user: user,
        file: AttachmentDraft(name: name, bytes: bytes),
        ticket: ticket,
      );
      _scrollToBottom();
    } catch (_) {
      _toast("Fichier non envoyé.");
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final ticket = context.watch<TicketProvider>().byId(widget.ticketId);
    final closed = ticket?.status == TicketStatus.ferme;

    return Scaffold(
      body: Stack(
        children: [
          // Tache décorative en haut à gauche (comme la maquette)
          Positioned(
            top: -70,
            left: -80,
            child: Container(
              width: 230,
              height: 230,
              decoration: const BoxDecoration(
                color: AppColors.blob,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _Header(
                  reference: ticket?.reference ?? '',
                  onBack: () => context.canPop()
                      ? context.pop()
                      : context.go(AppRoutes.ticketDetail(widget.ticketId)),
                ),
                if (ticket != null) _TicketMiniCard(ticket: ticket),
                Expanded(child: _buildMessages(user)),
                if (closed)
                  const _ClosedBar()
                else
                  _InputBar(
                    controller: _textCtrl,
                    busy: _uploading,
                    onAttach: () => _attach(user),
                    onSend: () => _sendText(user),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessages(AppUser? user) {
    return StreamBuilder<List<Comment>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Impossible de charger la discussion.\nVérifiez les règles Firestore (comments).',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final msgs = snap.data!;
        if (msgs.isEmpty) {
          return const Center(
            child: Text(
              'Aucun message pour le moment.\nÉcrivez le premier !',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.grey),
            ),
          );
        }

        // Liste inversée : index 0 = dernier message (reste collé en bas)
        return ListView.builder(
          controller: _scroll,
          reverse: true,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          itemCount: msgs.length,
          itemBuilder: (_, i) {
            final idx = msgs.length - 1 - i;
            final m = msgs[idx];
            final prev = idx > 0 ? msgs[idx - 1] : null;
            final showSeparator = prev == null ||
                m.createdAt.difference(prev.createdAt).inMinutes > 30;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showSeparator)
                  _DateSeparator(label: formatChatSeparator(m.createdAt)),
                _MessageRow(message: m, mine: m.senderId == user?.id),
              ],
            );
          },
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// En-tête et carte du ticket
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  final String reference;
  final VoidCallback onBack;
  const _Header({required this.reference, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            elevation: 2,
            shadowColor: AppColors.primary.withValues(alpha: 0.25),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Icon(Icons.chevron_left,
                    color: AppColors.primary, size: 22),
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Discussion du ticket',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                if (reference.isNotEmpty)
                  Text(
                    reference,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 38), // équilibre le bouton retour
        ],
      ),
    );
  }
}

class _TicketMiniCard extends StatelessWidget {
  final Ticket ticket;
  const _TicketMiniCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.blob,
              shape: BoxShape.circle,
            ),
            child: Icon(TicketCategory.icon(ticket.category),
                color: AppColors.dark, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: TicketCategory.color(ticket.category),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        ticket.category,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: AppColors.border,
                    ),
                    const Icon(Icons.calendar_today_outlined,
                        size: 13, color: AppColors.dark),
                    const SizedBox(width: 4),
                    Text(formatDate(ticket.createdAt),
                        style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status: ticket.status),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Messages
// ---------------------------------------------------------------------------

class _DateSeparator extends StatelessWidget {
  final String label;
  const _DateSeparator({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.border)),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.blob,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
          const Expanded(child: Divider(color: AppColors.border)),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final bool support;
  const _Avatar({required this.name, required this.support});

  String get _initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: support
          ? const Icon(Icons.support_agent, color: Colors.white, size: 22)
          : Text(
              _initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  final Comment message;
  final bool mine;
  const _MessageRow({required this.message, required this.mine});

  Future<void> _download(BuildContext context) async {
    try {
      await FilePicker.saveFile(
        dialogTitle: 'Enregistrer le fichier',
        fileName: message.fileName,
        bytes: message.bytes,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Téléchargement impossible.')),
        );
      }
    }
  }

  void _openImage(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: InteractiveViewer(child: Image.memory(message.bytes)),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final c = message;

    // --- Image ---
    if (c.isImage && c.bytes.isNotEmpty) {
      return GestureDetector(
        onTap: () => _openImage(context),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240, maxHeight: 280),
            child: Image.memory(c.bytes, fit: BoxFit.cover),
          ),
        ),
      );
    }

    // --- Fichier (PDF) ---
    if (c.isFile) {
      return Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.picture_as_pdf,
                color: Color(0xFFE53935), size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.dark,
                    ),
                  ),
                  Text(c.sizeLabel,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.grey)),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _download(context),
              icon: const Icon(Icons.download_outlined,
                  color: AppColors.primary),
            ),
          ],
        ),
      );
    }

    // --- Texte ---
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: mine ? const Color(0xFFDAD8F7) : const Color(0xFFEDECFB),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(16),
          topRight: const Radius.circular(16),
          bottomLeft: Radius.circular(mine ? 16 : 4),
          bottomRight: Radius.circular(mine ? 4 : 16),
        ),
      ),
      child: Text(
        c.text,
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.dark,
          height: 1.35,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = message;
    final maxW = math.min(MediaQuery.sizeOf(context).width * 0.68, 360.0);

    final content = Column(
      crossAxisAlignment:
          mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: _content(context),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatHour(c.createdAt),
              style: const TextStyle(fontSize: 10, color: AppColors.grey),
            ),
            if (mine) ...[
              const SizedBox(width: 4),
              Icon(
                c.pending ? Icons.access_time : Icons.done_all,
                size: 14,
                color: AppColors.primary,
              ),
            ],
          ],
        ),
      ],
    );

    final avatar = _Avatar(name: c.senderName, support: c.fromSupport);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment:
            mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: mine
            ? [Flexible(child: content), const SizedBox(width: 8), avatar]
            : [avatar, const SizedBox(width: 8), Flexible(child: content)],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Zone de saisie
// ---------------------------------------------------------------------------

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool busy;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  const _InputBar({
    required this.controller,
    required this.busy,
    required this.onAttach,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          busy
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                )
              : IconButton(
                  onPressed: onAttach,
                  icon: const Icon(Icons.attach_file,
                      color: AppColors.primary, size: 26),
                ),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'Écrire un message ...',
                hintStyle: TextStyle(
                  color: AppColors.grey.withValues(alpha: 0.8),
                  fontSize: 14,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: _border(AppColors.blob),
                enabledBorder: _border(AppColors.blob),
                focusedBorder: _border(AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: onSend,
            icon: const Icon(Icons.send, color: AppColors.primary, size: 28),
          ),
        ],
      ),
    );
  }
}

OutlineInputBorder _border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: c, width: 1.2),
    );

class _ClosedBar extends StatelessWidget {
  const _ClosedBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: AppColors.blob,
      child: const Text(
        'Ce ticket est fermé : la discussion est terminée.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.grey, fontSize: 13),
      ),
    );
  }
}
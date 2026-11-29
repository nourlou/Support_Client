import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart' show compute;
import '../core/image_utils.dart';
import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../models/attachment_draft.dart';
import '../models/ticket.dart';
import '../providers/ticket_provider.dart';
import '../widgets/auth_background.dart';
import '../widgets/primary_button.dart';

/// 06 - Création de tickets
class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  static const _maxFiles = 3;
  static const _maxBytes = 500 * 1024; // 500 Ko par fichier

  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String? _category;
  TicketPriority _priority = TicketPriority.moyenne;
  final List<AttachmentDraft> _files = [];
  bool _sending = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

    Future<void> _pickFiles() async {
    if (_files.length >= _maxFiles) {
      _toast('Maximum $_maxFiles fichiers.');
      return;
    }
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'gif', 'webp', 'pdf'],
        allowMultiple: true,
        withData: true,
      );
      if (result == null) return; // l'utilisateur a annulé

      for (final f in result.files) {
        if (_files.length >= _maxFiles) {
          _toast('Maximum $_maxFiles fichiers.');
          break;
        }

        var bytes = f.bytes;
        if (bytes == null) {
          _toast('Impossible de lire "${f.name}".');
          continue;
        }
        var name = f.name;

        final ext = name.contains('.') ? name.split('.').last.toLowerCase() : '';
        final isImage = const ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);

        if (bytes.length > _maxBytes) {
          if (!isImage) {
            _toast('"$name" dépasse 500 Ko (les PDF ne sont pas compressés).');
            continue;
          }
          final compressed = await compute(compressImage, bytes);
          if (compressed == null) {
            _toast('Impossible de compresser "$name" sous 500 Ko.');
            continue;
          }
          bytes = compressed;
          // L'image est maintenant un JPEG : on adapte l'extension
          name = '${name.substring(0, name.lastIndexOf('.'))}.jpg';
        }

        _files.add(AttachmentDraft(name: name, bytes: bytes));
      }
      if (mounted) setState(() {});
    } catch (_) {
      _toast('Impossible de sélectionner le fichier.');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    try {
      await context.read<TicketProvider>().createTicket(
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            category: _category!,
            priority: _priority,
            attachments: _files,
          );
      if (!mounted) return;
      _toast('Ticket envoyé avec succès !');
      context.canPop() ? context.pop() : context.go(AppRoutes.home);
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      _toast("Envoi impossible. Vérifiez votre connexion et les règles Firestore.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- En-tête ---
                Row(
                  children: [
                    Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      elevation: 2,
                      shadowColor: AppColors.primary.withValues(alpha: 0.25),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => context.canPop()
                            ? context.pop()
                            : context.go(AppRoutes.home),
                        child: const SizedBox(
                          width: 38,
                          height: 38,
                          child: Icon(Icons.chevron_left,
                              color: AppColors.primary, size: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      'Créer un ticket',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.dark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // --- Catégorie ---
                const _FieldLabel('Catégorie', required: true),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(14),
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.primary),
                  hint: const Text('Sélectionnez une catégorie',
                      style: TextStyle(fontSize: 13)),
                  decoration: _decoration(''),
                  items: TicketCategory.all
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c, style: const TextStyle(fontSize: 14)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v),
                  validator: (v) => v == null ? 'Choisissez une catégorie' : null,
                ),
                const SizedBox(height: 16),

                // --- Titre ---
                const _FieldLabel('Titre', required: true),
                TextFormField(
                  controller: _titleCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration('Ex: Problème d\'inscription'),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Titre trop court (5 caractères min.)'
                      : null,
                ),
                const SizedBox(height: 16),

                // --- Description ---
                const _FieldLabel('Description', required: true),
                TextFormField(
                  controller: _descCtrl,
                  minLines: 4,
                  maxLines: 6,
                  keyboardType: TextInputType.multiline,
                  decoration: _decoration('Décrivez votre demande en détail...'),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Description trop courte (10 caractères min.)'
                      : null,
                ),
                const SizedBox(height: 20),

                // --- Priorité ---
                const _FieldLabel('Priorité'),
                Row(
                  children: [
                    _PriorityChip(
                      label: 'Basse',
                      bg: const Color(0xFF9BEBA9),
                      fg: const Color(0xFF1E7A34),
                      selected: _priority == TicketPriority.basse,
                      onTap: () => setState(() => _priority = TicketPriority.basse),
                    ),
                    const SizedBox(width: 10),
                    _PriorityChip(
                      label: 'Moyenne',
                      bg: const Color(0xFFFFD6A8),
                      fg: const Color(0xFFF57C00),
                      selected: _priority == TicketPriority.moyenne,
                      onTap: () => setState(() => _priority = TicketPriority.moyenne),
                    ),
                    const SizedBox(width: 10),
                    _PriorityChip(
                      label: 'Haute',
                      bg: const Color(0xFFFAC5A5),
                      fg: const Color(0xFFE53935),
                      selected: _priority == TicketPriority.haute,
                      onTap: () => setState(() => _priority = TicketPriority.haute),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // --- Fichiers ---
                const _FieldLabel('Joindre des fichiers'),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pickFiles,
                  child: CustomPaint(
                    painter: _DashedBorderPainter(
                      color: AppColors.primary.withValues(alpha: 0.45),
                      radius: 16,
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      decoration: BoxDecoration(
                        color: AppColors.blob.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.upload_file,
                              color: AppColors.primary, size: 30),
                          SizedBox(height: 8),
                          Text(
                            'Ajouter des fichiers',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Images, PDF (3 max, 500 Ko chacun)',
                            style: TextStyle(fontSize: 11, color: AppColors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                for (int i = 0; i < _files.length; i++)
                  _FileTile(
                    file: _files[i],
                    onRemove: () => setState(() => _files.removeAt(i)),
                  ),
                const SizedBox(height: 28),

                // --- Envoyer ---
                PrimaryButton(
                  label: 'Envoyer',
                  isLoading: _sending,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Composants locaux
// ---------------------------------------------------------------------------

OutlineInputBorder _border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c, width: 1.2),
    );

InputDecoration _decoration(String hint) => InputDecoration(
      hintText: hint.isEmpty ? null : hint,
      hintStyle: TextStyle(
        color: AppColors.grey.withValues(alpha: 0.8),
        fontSize: 13,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: _border(AppColors.blob),
      enabledBorder: _border(AppColors.blob),
      focusedBorder: _border(AppColors.primary),
      errorBorder: _border(Colors.red),
      focusedErrorBorder: _border(Colors.red),
    );

class _FieldLabel extends StatelessWidget {
  final String text;
  final bool required;
  const _FieldLabel(this.text, {this.required = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.dark,
          ),
          children: [
            if (required)
              const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final bool selected;
  final VoidCallback onTap;

  const _PriorityChip({
    required this.label,
    required this.bg,
    required this.fg,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? fg : Colors.transparent,
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(Icons.check, size: 15, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileTile extends StatelessWidget {
  final AttachmentDraft file;
  final VoidCallback onRemove;
  const _FileTile({required this.file, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            file.isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                  ),
                ),
                Text(
                  file.sizeLabel,
                  style: const TextStyle(fontSize: 11, color: AppColors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 20, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}

/// Bordure en pointillés (zone "Ajouter des fichiers").
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(radius),
      ));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
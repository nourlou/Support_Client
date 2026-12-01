import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../models/ticket.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/ticket_provider.dart';

/// 12 - Profil
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final tp = context.watch<TicketProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();

    final parts =
        user.name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.isEmpty
        ? '?'
        : parts.length == 1
            ? parts.first[0].toUpperCase()
            : (parts[0][0] + parts[1][0]).toUpperCase();

    final isSupport = user.role == UserRole.support;

    return Stack(
      children: [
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
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                      onTap: () => context.go(AppRoutes.home),
                      child: const SizedBox(
                        width: 38,
                        height: 38,
                        child: Icon(Icons.chevron_left,
                            color: AppColors.primary, size: 22),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Profil',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.dark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 38),
                ],
              ),
              const SizedBox(height: 18),

              // --- Carte utilisateur ---
              Container(
                padding: const EdgeInsets.all(14),
                decoration: _cardDecoration(),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(0xFFA99DF2),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () => _toast(
                                context, 'Photo de profil : bientôt disponible.'),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                              ),
                              child: const Icon(Icons.photo_camera_outlined,
                                  size: 15, color: AppColors.primary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.mail_outline,
                                  size: 20, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  user.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.blob,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isSupport ? Icons.support_agent : Icons.school,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isSupport
                                      ? 'Support (Administrateur)'
                                      : 'Client (Étudiant)',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // --- Statistiques ---
              Row(
                children: [
                  _StatTile(
                    badge: const Icon(Icons.confirmation_number_outlined,
                        size: 22, color: AppColors.primary),
                    value: tp.tickets.length,
                    label: 'Total',
                    sub: 'Tickets créés',
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    badge: _dot(TicketStatus.enCours.color, Icons.access_time),
                    value: tp.countOf(TicketStatus.enCours),
                    label: 'En cours',
                    sub: 'En traitement',
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    badge: _dot(TicketStatus.resolu.color, null),
                    value: tp.countOf(TicketStatus.resolu),
                    label: 'Résolus',
                    sub: 'Tickets résolus',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // --- Compte ---
              _Section(
                icon: Icons.person,
                title: 'Compte',
                children: [
                  _Row(
                    icon: Icons.manage_accounts,
                    color: AppColors.primary,
                    title: 'Modifier le profil',
                    onTap: () => _editProfile(context, user),
                  ),
                  _Row(
                    icon: Icons.lock,
                    color: const Color(0xFFFFB820),
                    title: 'Changer le mot de passe',
                    onTap: () => _changePassword(context),
                  ),
                  _Row(
                    icon: Icons.school,
                    color: AppColors.primary,
                    title: 'Informations universitaires',
                    subtitle: user.hasUniversityInfo
                        ? [
                            if (user.studentId?.isNotEmpty ?? false)
                              'N° ${user.studentId}',
                            if (user.field?.isNotEmpty ?? false) user.field!,
                          ].join(' • ')
                        : 'N° étudiant, filière',
                    onTap: () => _editUniversity(context, user),
                  ),
                ],
              ),

              // --- Préférences ---
              _Section(
                icon: Icons.settings,
                title: 'Préférences',
                children: [
                  _Row(
                    icon: Icons.notifications_active,
                    color: const Color(0xFFF59E0B),
                    title: 'Notifications',
                    trailing: Switch(
                      value: settings.notificationsEnabled,
                      activeTrackColor: AppColors.primary,
                      onChanged: (v) =>
                          context.read<SettingsProvider>().setNotifications(v),
                    ),
                  ),
                  _Row(
                    icon: Icons.dark_mode,
                    color: AppColors.dark,
                    title: 'Mode sombre',
                    trailing: Switch(
                      value: false,
                      onChanged: (_) => _toast(
                          context, 'Mode sombre : bientôt disponible.'),
                    ),
                  ),
                  _Row(
                    icon: Icons.language,
                    color: const Color(0xFF5AA7F5),
                    title: 'Langue',
                    trailing: PopupMenuButton<String>(
                      onSelected: (_) {},
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'fr', child: Text('Français  ✓')),
                        PopupMenuItem(
                            enabled: false, child: Text('English (bientôt)')),
                        PopupMenuItem(
                            enabled: false, child: Text('العربية (bientôt)')),
                      ],
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Français',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          Icon(Icons.expand_more, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // --- Aide ---
              _Section(
                icon: Icons.help_outline,
                title: 'Aide',
                children: [
                  _Row(
                    icon: Icons.menu_book,
                    color: const Color(0xFF5AA7F5),
                    title: 'FAQ',
                    onTap: () => context.go(AppRoutes.faq),
                  ),
                  _Row(
                    icon: Icons.headset_mic,
                    color: AppColors.primary,
                    title: 'Contacter le support',
                    onTap: () => context.push(AppRoutes.newTicket),
                  ),
                  _Row(
                    icon: Icons.description,
                    color: const Color(0xFF5AA7F5),
                    title: "Condition d'utilisation",
                    onTap: () => _showTerms(context),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // --- Déconnexion ---
              SizedBox(
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () => auth.logout(),
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    'Se déconnecter',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE53935),
                    side: const BorderSide(color: Color(0xFFE53935)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Actions
// ---------------------------------------------------------------------------

void _toast(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

Future<bool?> _openSheet(BuildContext context, Widget child) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (_) => child,
  );
}

Future<void> _editProfile(BuildContext context, AppUser user) async {
  final auth = context.read<AuthProvider>();
  final ok = await _openSheet(
    context,
    _SheetForm(
      title: 'Modifier le profil',
      submitLabel: 'Enregistrer',
      fields: [
        _FieldSpec(
          label: 'Nom et prénom',
          initial: user.name,
          validate: (v) => v.trim().length < 2 ? 'Nom trop court' : null,
        ),
      ],
      onSubmit: (v) async {
        final ok = await auth.updateProfile(name: v[0].trim());
        return ok ? null : (auth.error ?? 'Modification impossible.');
      },
    ),
  );
  if (ok == true && context.mounted) _toast(context, 'Profil mis à jour.');
}

Future<void> _editUniversity(BuildContext context, AppUser user) async {
  final auth = context.read<AuthProvider>();
  final ok = await _openSheet(
    context,
    _SheetForm(
      title: 'Informations universitaires',
      submitLabel: 'Enregistrer',
      fields: [
        _FieldSpec(label: 'N° étudiant', initial: user.studentId ?? ''),
        _FieldSpec(label: 'Filière / classe', initial: user.field ?? ''),
      ],
      onSubmit: (v) async {
        final ok =
            await auth.updateProfile(studentId: v[0].trim(), field: v[1].trim());
        return ok ? null : (auth.error ?? 'Modification impossible.');
      },
    ),
  );
  if (ok == true && context.mounted) _toast(context, 'Informations enregistrées.');
}

Future<void> _changePassword(BuildContext context) async {
  final auth = context.read<AuthProvider>();
  if (!auth.canChangePassword) {
    _toast(context,
        'Votre compte utilise Google : le mot de passe se gère chez Google.');
    return;
  }
  final ok = await _openSheet(
    context,
    _SheetForm(
      title: 'Changer le mot de passe',
      submitLabel: 'Modifier',
      fields: [
        _FieldSpec(
          label: 'Mot de passe actuel',
          obscure: true,
          validate: (v) => v.isEmpty ? 'Requis' : null,
        ),
        _FieldSpec(
          label: 'Nouveau mot de passe',
          obscure: true,
          validate: (v) => v.length < 6 ? '6 caractères minimum' : null,
        ),
        _FieldSpec(
          label: 'Confirmer le nouveau mot de passe',
          obscure: true,
          validate: (v) => v.isEmpty ? 'Requis' : null,
        ),
      ],
      onSubmit: (v) async {
        if (v[1] != v[2]) return 'Les mots de passe ne correspondent pas.';
        if (v[0] == v[1]) return 'Le nouveau mot de passe doit être différent.';
        final ok = await auth.changePassword(current: v[0], next: v[1]);
        return ok ? null : (auth.error ?? 'Modification impossible.');
      },
    ),
  );
  if (ok == true && context.mounted) _toast(context, 'Mot de passe modifié.');
}

void _showTerms(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Conditions d'utilisation"),
      content: const SingleChildScrollView(
        child: Text(
          "DEVMOB SupportClient permet de soumettre des demandes à l'équipe support "
          "de votre établissement et de suivre leur traitement.\n\n"
          "• Les informations saisies (nom, e-mail, contenu des tickets et fichiers joints) "
          "sont visibles par l'équipe support.\n"
          "• Merci de ne pas transmettre de mot de passe dans un ticket.\n"
          "• Tout usage abusif du service peut entraîner la suspension du compte.\n\n"
          "Ce texte est un exemple : à remplacer par les conditions officielles.",
          style: TextStyle(height: 1.4),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Fermer'),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Composants
// ---------------------------------------------------------------------------

BoxDecoration _cardDecoration() => BoxDecoration(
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
    );

Widget _dot(Color color, IconData? icon) => Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: icon == null ? null : Icon(icon, size: 14, color: Colors.white),
    );

class _StatTile extends StatelessWidget {
  final Widget badge;
  final int value;
  final String label;
  final String sub;
  const _StatTile({
    required this.badge,
    required this.value,
    required this.label,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            badge,
            const SizedBox(height: 4),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.dark,
              ),
            ),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5, color: AppColors.dark)),
            Text(sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10.5, color: AppColors.grey)),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;
  const _Section({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.blob,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
              ],
            ),
          ),
          for (int i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _Row({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 11, color: AppColors.grey),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (onTap != null)
              const Icon(Icons.chevron_right,
                  color: AppColors.primary, size: 26),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Formulaire en feuille du bas (réutilisé pour les 3 modifications)
// ---------------------------------------------------------------------------

class _FieldSpec {
  final String label;
  final String initial;
  final bool obscure;
  final String? Function(String value)? validate;

  const _FieldSpec({
    required this.label,
    this.initial = '',
    this.obscure = false,
    this.validate,
  });
}

class _SheetForm extends StatefulWidget {
  final String title;
  final String submitLabel;
  final List<_FieldSpec> fields;

  /// Retourne un message d'erreur, ou null si tout s'est bien passé.
  final Future<String?> Function(List<String> values) onSubmit;

  const _SheetForm({
    required this.title,
    required this.submitLabel,
    required this.fields,
    required this.onSubmit,
  });

  @override
  State<_SheetForm> createState() => _SheetFormState();
}

class _SheetFormState extends State<_SheetForm> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _ctrls = [
    for (final f in widget.fields) TextEditingController(text: f.initial),
  ];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _ctrls) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await widget.onSubmit(_ctrls.map((c) => c.text).toList());
    if (!mounted) return;
    if (err == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 16),
              for (int i = 0; i < widget.fields.length; i++) ...[
                TextFormField(
                  controller: _ctrls[i],
                  obscureText: widget.fields[i].obscure,
                  decoration: InputDecoration(
                    labelText: widget.fields[i].label,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  validator: (v) => widget.fields[i].validate?.call(v ?? ''),
                ),
                const SizedBox(height: 12),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red, fontSize: 13)),
                ),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _busy ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(
                          widget.submitLabel,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_router.dart';
import '../core/app_theme.dart';
import '../data/faq_data.dart';

/// 11 - FAQ
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _open = 'Informatique'; // catégorie dépliée

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // Recherche insensible aux accents et à la casse
  static const _accents = {
    'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a', 'ç': 'c',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ñ': 'n', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'ú': 'u', 'ù': 'u', 'û': 'u',
    'ü': 'u', 'œ': 'o',
  };

  static String _norm(String s) {
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      b.write(_accents[ch] ?? ch);
    }
    return b.toString();
  }

  List<(String, FaqItem)> _search() {
    final tokens = _norm(_query)
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final results = <(String, FaqItem)>[];
    for (final c in faqCategories) {
      for (final item in c.items) {
        final haystack = _norm(
            '${item.question} ${item.answer} ${item.keywords.join(' ')} ${c.name}');
        if (tokens.every(haystack.contains)) results.add((c.name, item));
      }
    }
    return results;
  }

  void _showAnswer(FaqItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.question,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                item.answer,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.dark,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.push(AppRoutes.newTicket);
                  },
                  icon: const Icon(Icons.confirmation_number_outlined),
                  label: const Text("Toujours besoin d'aide ? Créer un ticket"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searching = _query.trim().isNotEmpty;
    final results = searching ? _search() : const <(String, FaqItem)>[];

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
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    // --- En-tête ---
                    Row(
                      children: [
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 2,
                          shadowColor:
                              AppColors.primary.withValues(alpha: 0.25),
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
                        const Expanded(
                          child: Text(
                            'FAQ',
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
                    const SizedBox(height: 10),
                    const Center(child: _FaqIllustration()),
                    const SizedBox(height: 14),

                    // --- Recherche ---
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Rechercher une question ....',
                        hintStyle: TextStyle(
                          color: AppColors.grey.withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(Icons.search,
                            color: AppColors.primary, size: 26),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close,
                                    size: 20, color: AppColors.grey),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                        border: _border(AppColors.blob),
                        enabledBorder: _border(AppColors.blob),
                        focusedBorder: _border(AppColors.primary),
                      ),
                    ),
                    const SizedBox(height: 18),

                    if (searching) ..._searchResults(results) else ..._browse(),
                  ],
                ),
              ),
              const _HelpBanner(),
            ],
          ),
        ),
      ],
    );
  }

  // --- Résultats de recherche ---
  List<Widget> _searchResults(List<(String, FaqItem)> results) {
    return [
      Text(
        'Résultats (${results.length})',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.dark,
        ),
      ),
      const SizedBox(height: 12),
      if (results.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            'Aucune réponse trouvée pour « ${_query.trim()} ».\n'
            'Créez un ticket, notre équipe vous aidera.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.grey),
          ),
        )
      else
        for (final r in results)
          _QuestionTile(
            question: r.$2.question,
            subtitle: r.$1,
            onTap: () => _showAnswer(r.$2),
          ),
    ];
  }

  // --- Navigation par catégories ---
  List<Widget> _browse() {
    return [
      const Text(
        'Catégories',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.dark,
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final c in faqCategories)
              _CategoryChip(
                label: c.name,
                selected: _open == c.name,
                onTap: () => setState(() => _open = c.name),
              ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      for (final c in faqCategories)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: _open == c.name ? _expanded(c) : _collapsed(c),
          ),
        ),
    ];
  }

  Widget _collapsed(FaqCategory c) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _open = c.name),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Text(
                c.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(width: 10),
              _CountPill(count: c.items.length),
              const Spacer(),
              const Icon(Icons.expand_more, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _expanded(FaqCategory c) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      decoration: BoxDecoration(
        color: AppColors.blob,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _open = null),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              child: Row(
                children: [
                  Text(
                    c.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _CountPill(count: c.items.length),
                  const Spacer(),
                  const Icon(Icons.expand_less, color: AppColors.primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          for (final item in c.items)
            _QuestionTile(
              question: item.question,
              onTap: () => _showAnswer(item),
            ),
        ],
      ),
    );
  }
}

OutlineInputBorder _border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: 1.2),
    );

// ---------------------------------------------------------------------------
// Composants
// ---------------------------------------------------------------------------

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.blob,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? Colors.white : AppColors.dark,
            ),
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  final int count;
  const _CountPill({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE4E4EE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$count question${count > 1 ? 's' : ''}',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.dark,
        ),
      ),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  final String question;
  final String? subtitle;
  final VoidCallback onTap;
  const _QuestionTile({
    required this.question,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.dark,
                        ),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            subtitle!,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    color: AppColors.primary, size: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Illustration "FAQ" dessinée avec des icônes
/// (remplaçable par une image : Image.asset('assets/faq.png')).
class _FaqIllustration extends StatelessWidget {
  const _FaqIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      height: 118,
      decoration: BoxDecoration(
        color: AppColors.blob,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 16,
            bottom: 10,
            child: Icon(Icons.menu_book,
                size: 58, color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          const Positioned(
            left: 18,
            top: 8,
            child: Icon(Icons.help, size: 44, color: AppColors.primary),
          ),
          const Positioned(
            right: 18,
            top: 12,
            child: Icon(Icons.search, size: 32, color: AppColors.primary),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'FAQ',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bandeau fixe en bas : "Vous ne trouvez pas votre réponse ?"
class _HelpBanner extends StatelessWidget {
  const _HelpBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE4E4EE),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vous ne trouvez pas votre réponse ?',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Créez un ticket et notre équipe vous aidera',
                  style: TextStyle(fontSize: 11.5, color: AppColors.dark),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => context.push(AppRoutes.newTicket),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Créer un ticket',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
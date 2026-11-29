import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:support_client/models/ticket.dart';
import 'package:support_client/widgets/ticket_card.dart';

import '../core/app_theme.dart';
import '../models/ticket.dart';
import '../providers/auth_provider.dart';
import '../providers/ticket_provider.dart';
import '../widgets/greeting_header.dart';
import '../widgets/ticket_list_card.dart';

/// 07 - Mes tickets
class TicketsListScreen extends StatefulWidget {
  const TicketsListScreen({super.key});

  @override
  State<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends State<TicketsListScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  TicketStatus? _filter; // null = Tous

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Ticket> _filtered(List<Ticket> all) {
    final q = _query.trim().toLowerCase();
    return all.where((t) {
      if (_filter != null && t.status != _filter) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          t.category.toLowerCase().contains(q) ||
          t.reference.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<TicketProvider>();
    final isSupport = context.watch<AuthProvider>().isSupport;
    final items = _filtered(tp.tickets);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GreetingHeader(
              subtitle: isSupport ? 'Toutes les demandes' : 'Voici vos demandes',
            ),
            const SizedBox(height: 22),

            // --- Titre ---
            const Row(
              children: [
                Icon(Icons.confirmation_number_outlined,
                    color: AppColors.primary, size: 26),
                SizedBox(width: 10),
                Text(
                  'Mes Tickets',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // --- Recherche ---
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Rechercher un ticket ....',
                hintStyle: TextStyle(
                  color: AppColors.grey.withValues(alpha: 0.8),
                  fontSize: 14,
                ),
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.primary, size: 26),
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
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: _border(AppColors.blob),
                enabledBorder: _border(AppColors.blob),
                focusedBorder: _border(AppColors.primary),
              ),
            ),
            const SizedBox(height: 14),

            // --- Filtres par statut ---
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChip(
                    label: 'Tous',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  for (final s in TicketStatus.values)
                    _FilterChip(
                      label: s.label,
                      selected: _filter == s,
                      onTap: () => setState(() => _filter = s),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- Liste ---
            Expanded(child: _buildBody(tp, items)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(TicketProvider tp, List<Ticket> items) {
    if (tp.error != null) {
      return Center(
        child: Text(tp.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red)),
      );
    }
    if (tp.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      final noTickets = tp.tickets.isEmpty;
      return Center(
        child: Text(
          noTickets
              ? 'Aucun ticket pour le moment.'
              : 'Aucun ticket ne correspond à votre recherche.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.grey),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: items.length,
      itemBuilder: (_, i) => TicketListCard(
        ticket: items[i],
        onTap: () {
          // TODO (étape suivante) : ouvrir le détail + fil de discussion
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Détail de ${items[i].reference} : bientôt')),
          );
        },
      ),
    );
  }
}

OutlineInputBorder _border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: 1.2),
    );

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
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
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: selected ? 14 : 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
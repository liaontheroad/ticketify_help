import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/ticket/ticket_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/entities.dart';
import '../../widgets/common/status_badge.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../widgets/ticket/priority_badge.dart';

class TicketListPage extends StatefulWidget {
  const TicketListPage({super.key});
  @override
  State<TicketListPage> createState() => _TicketListPageState();
}

class _TicketListPageState extends State<TicketListPage> {
  String? _filterStatus;
  String? _filterPriority;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  void _loadTickets() {
    context.read<TicketBloc>().add(TicketListRequested(status: _filterStatus, priority: _filterPriority));
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final isStaff = authState is AuthAuthenticated && authState.user.isHelpdesk;

    return Scaffold(
      appBar: AppBar(
        title: Text(isStaff ? 'All Tickets' : 'My Tickets'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), onPressed: _showFilterSheet),
          if (!isStaff)
            IconButton(icon: const Icon(Icons.add), onPressed: () => context.push('/tickets/create')),
        ],
      ),
      body: Column(children: [
        if (_filterStatus != null || _filterPriority != null) _ActiveFilters(
          status: _filterStatus, priority: _filterPriority,
          onClear: () => setState(() { _filterStatus = null; _filterPriority = null; _loadTickets(); }),
        ),
        Expanded(child: BlocBuilder<TicketBloc, TicketState>(
          builder: (context, state) {
            if (state is TicketLoading) return const _TicketListSkeleton();
            if (state is TicketError) return _ErrorView(message: state.message, onRetry: _loadTickets);
            if (state is TicketListLoaded) {
              if (state.tickets.isEmpty) return const _EmptyTickets();
              return RefreshIndicator(
                onRefresh: () async => _loadTickets(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.tickets.length,
                  itemBuilder: (_, i) => _TicketCard(ticket: state.tickets[i]),
                ),
              );
            }
            return const SizedBox();
          },
        )),
      ]),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _FilterSheet(
        currentStatus: _filterStatus,
        currentPriority: _filterPriority,
        onApply: (status, priority) {
          setState(() { _filterStatus = status; _filterPriority = priority; });
          _loadTickets();
        },
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final TicketEntity ticket;
  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/tickets/${ticket.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(ticket.title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
              StatusBadge(status: ticket.status),
            ]),
            const SizedBox(height: 6),
            Text(ticket.description,
                style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),
            Row(children: [
              PriorityBadge(priority: ticket.priority),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(ticket.category, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
              ),
              const Spacer(),
              Icon(Icons.comment_outlined, size: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
              const SizedBox(width: 4),
              Text('${ticket.commentCount}',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
              const SizedBox(width: 12),
              Text(timeago.format(ticket.updatedAt),
                  style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4))),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _ActiveFilters extends StatelessWidget {
  final String? status, priority;
  final VoidCallback onClear;
  const _ActiveFilters({this.status, this.priority, required this.onClear});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.primaryColor.withOpacity(0.05),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        const Icon(Icons.filter_list, size: 14, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        if (status != null) _Chip(status!),
        if (priority != null) _Chip(priority!),
        const Spacer(),
        GestureDetector(onTap: onClear,
            child: const Text('Clear', style: TextStyle(color: AppTheme.primaryColor, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(right: 6),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppTheme.primaryColor.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.primaryColor)),
  );
}

class _FilterSheet extends StatefulWidget {
  final String? currentStatus, currentPriority;
  final Function(String?, String?) onApply;
  const _FilterSheet({this.currentStatus, this.currentPriority, required this.onApply});
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  String? _status, _priority;

  @override
  void initState() {
    super.initState();
    _status = widget.currentStatus;
    _priority = widget.currentPriority;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Filter Tickets', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        const Text('Status', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['open', 'in_progress', 'resolved', 'closed'].map((s) =>
            ChoiceChip(label: Text(s.statusLabel), selected: _status == s,
                onSelected: (_) => setState(() => _status = _status == s ? null : s))).toList()),
        const SizedBox(height: 16),
        const Text('Priority', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: ['low', 'medium', 'high', 'critical'].map((p) =>
            ChoiceChip(label: Text(p.toUpperCase()), selected: _priority == p,
                onSelected: (_) => setState(() => _priority = _priority == p ? null : p))).toList()),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () { Navigator.pop(context); widget.onApply(null, null); }, child: const Text('Clear'))),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(context); widget.onApply(_status, _priority); }, child: const Text('Apply'))),
        ]),
      ]),
    );
  }
}

class _EmptyTickets extends StatelessWidget {
  const _EmptyTickets();
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.inbox_outlined, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3)),
    const SizedBox(height: 16),
    const Text('No tickets found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
    const SizedBox(height: 8),
    Text('Create a ticket to get started', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
  ]));
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Icon(Icons.error_outline, size: 48, color: AppTheme.dangerColor),
    const SizedBox(height: 12),
    Text(message, textAlign: TextAlign.center),
    const SizedBox(height: 16),
    ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
  ]));
}

class _TicketListSkeleton extends StatelessWidget {
  const _TicketListSkeleton();
  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: const EdgeInsets.all(16), itemCount: 5,
    itemBuilder: (_, __) => Card(margin: const EdgeInsets.only(bottom: 12), child: const SizedBox(height: 100)),
  );
}

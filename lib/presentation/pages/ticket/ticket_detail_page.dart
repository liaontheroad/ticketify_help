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
import '../../widgets/ticket/assign_helpdesk_sheet.dart';

class TicketDetailPage extends StatefulWidget {
  final String ticketId;
  const TicketDetailPage({super.key, required this.ticketId});
  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  final _commentCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<TicketBloc>().add(
      TicketDetailRequested(widget.ticketId),
    );
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submitComment() {
    final text = _commentCtrl.text.trim();

    if (text.isEmpty) return;

    context.read<TicketBloc>().add(
      CommentAddRequested(
        ticketId: widget.ticketId,
        content: text,
      ),
    );

    _commentCtrl.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    final isStaff =
        authState is AuthAuthenticated &&
            authState.user.isHelpdesk;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ticket Detail"),
        actions: [
          if (isStaff)
            IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () => _showStaffActions(context),
            ),
        ],
      ),
      body: BlocConsumer<TicketBloc, TicketState>(
        listener: (context, state) {
          if (state is TicketUpdated) {
            context.read<TicketBloc>().add(
              TicketDetailRequested(widget.ticketId),
            );
          }
        },
        builder: (context, state) {
          if (state is TicketLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is TicketError) {
            return Center(
              child: Text(state.message),
            );
          }

          if (state is TicketDetailLoaded) {
            final ticket = state.ticket;
            return Column(
              children: [
                Expanded(
                  child: _TicketDetailContent(
                    ticket: state.ticket,
                    comments: state.comments,
                    history: state.history,
                  ),
                ),
                if (state.ticket.status != "closed")
                  _CommentInput(
                    controller: _commentCtrl,
                    onSubmit: _submitComment,
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      "This ticket has been closed.",
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showStaffActions(BuildContext context) {
    final authState = context.read<AuthBloc>().state;

    final isAdmin =
        authState is AuthAuthenticated &&
            authState.user.role == "admin";

    final isHelpdesk =
        authState is AuthAuthenticated &&
            authState.user.role == "helpdesk";

    final state = context.read<TicketBloc>().state;

    if (state is! TicketDetailLoaded) return;

    final ticket = state.ticket;

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              // ===========================
              // Assign Helpdesk (Admin)
              // ===========================
              if (isAdmin && ticket.status != "closed")
                ListTile(
                  leading: const Icon(Icons.person_add),
                  title: const Text("Assign Helpdesk"),
                  onTap: () async {
                    Navigator.pop(context);

                    await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (_) => BlocProvider.value(
                        value: context.read<TicketBloc>(),
                        child: AssignHelpdeskSheet(
                          ticket: (context.read<TicketBloc>().state
                          as TicketDetailLoaded)
                              .ticket,
                        ),
                      ),
                    );

                    if (context.mounted) {
                      context.read<TicketBloc>().add(
                        TicketDetailRequested(widget.ticketId),
                      );
                    }
                  },
                ),

              // ===========================
              // Finish Ticket (Helpdesk)
              // ===========================
              if (isHelpdesk && ticket.status != "closed")
                ListTile(
                  leading: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                  ),
                  title: const Text("Finish Ticket"),
                  onTap: () {
                    Navigator.pop(context);

                    context.read<TicketBloc>().add(
                      TicketFinishRequested(
                        ticketId: widget.ticketId,
                      ),
                    );
                  },
                ),

              // ===========================
              // Delete Ticket (Admin)
              // ===========================
              if (isAdmin)
                ListTile(
                  leading: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                  title: const Text(
                    "Delete Ticket",
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () async {
                    // Close bottom sheet first
                    Navigator.of(context).pop();

                    // Wait one frame so the bottom sheet is fully dismissed
                    await Future.delayed(const Duration(milliseconds: 150));

                    if (!context.mounted) return;

                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text("Delete Ticket"),
                        content: const Text(
                          "Are you sure you want to permanently delete this ticket?",
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(false),
                            child: const Text("Cancel"),
                          ),
                          FilledButton(
                            onPressed: () =>
                                Navigator.of(dialogContext).pop(true),
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true && context.mounted) {
                      print("DELETE CONFIRMED");

                      context.read<TicketBloc>().add(
                        TicketDeleteRequested(widget.ticketId),
                      );
                    }
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TicketDetailContent extends StatelessWidget {
  final TicketEntity ticket;
  final List<CommentEntity> comments;
  final List<TicketHistoryEntity> history;

  const _TicketDetailContent({
    required this.ticket,
    required this.comments,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        // =======================
        // Ticket Card
        // =======================

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ticket.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    StatusBadge(status: ticket.status),
                  ],
                ),

                const SizedBox(height: 16),

                Text(ticket.description),

                const Divider(height: 32),

                _InfoRow("Category", ticket.category),

                const SizedBox(height: 8),

                Row(
                  children: [
                    const Expanded(
                      child: _InfoRow("Priority", ""),
                    ),
                    PriorityBadge(priority: ticket.priority),
                  ],
                ),

                const SizedBox(height: 8),

                _InfoRow(
                  "Created",
                  timeago.format(ticket.createdAt),
                ),

                if (ticket.assignedToName != null) ...[
                  const SizedBox(height: 8),
                  _InfoRow(
                    "Assigned To",
                    ticket.assignedToName!,
                  ),
                ],
              ],
            ),
          ),
        ),

        // =======================
        // Timeline
        // =======================

        const SizedBox(height: 20),

        const Text(
          "Timeline",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        if (history.isEmpty)

          Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  "No history available.",
                ),
              ),
            ),
          )

        else

          ...history.map(
                (item) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(
                    Icons.history,
                    size: 18,
                  ),
                ),

                title: Text(item.status),

                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.description), const SizedBox(height: 4),
                    Text("${item.performedBy ?? 'System'} • ${timeago.format(item.createdAt)}", style: const TextStyle(fontSize: 12),
                    ),],
                ),
              ),
            ),
          ),
        if (ticket.attachmentUrls.isNotEmpty) ...[

          const SizedBox(height: 20),
          Text("Attachments (${ticket.attachmentUrls.length})", style: const TextStyle(fontWeight: FontWeight.bold,),),

          const SizedBox(height: 8),
          Wrap(spacing: 8, children: ticket.attachmentUrls.map((e) => _AttachmentChip(url: e),).toList(),),],

          const SizedBox(height: 20),
          Text("Comments (${comments.length})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16,),),

          const SizedBox(height: 8),
            if (comments.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              "No comments yet.",
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(.5),
              ),
            ),
          )

        else

          ...comments.map(
                (comment) => _CommentCard(
              comment: comment,
            ),
          ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  const _InfoRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Row(children: [
    Text('$label: ', style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5), fontWeight: FontWeight.w500)),
    Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
  ]);
}

class _TimelineItem extends StatelessWidget {
  final TicketHistoryEntity history;

  const _TimelineItem({
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Column(
          children: [

            CircleAvatar(
              radius: 7,
              backgroundColor: history.status == 'closed'
                  ? Colors.green
                  : Theme.of(context).primaryColor,
            ),

            Container(
              width: 2,
              height: 38,
              color: Colors.grey.shade300,
            ),
          ],
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  history.description,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                if (history.performedBy != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      history.performedBy!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                const SizedBox(height: 4),

                Text(
                  timeago.format(history.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
class _AttachmentChip extends StatelessWidget {
  final String url;
  const _AttachmentChip({required this.url});
  @override
  Widget build(BuildContext context) {
    final isImage = url.toLowerCase().endsWith('.jpg') || url.toLowerCase().endsWith('.png');
    return Chip(
      avatar: Icon(isImage ? Icons.image_outlined : Icons.attach_file, size: 14),
      label: Text(url.split('/').last, style: const TextStyle(fontSize: 11)),
      padding: EdgeInsets.zero,
    );
  }
}

class _CommentCard extends StatelessWidget {
  final CommentEntity comment;
  const _CommentCard({required this.comment});

  @override
  Widget build(BuildContext context) {
    final isStaff = comment.authorRole != 'user';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isStaff
            ? AppTheme.primaryColor.withOpacity(0.06)
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isStaff
            ? AppTheme.primaryColor.withOpacity(0.2)
            : Theme.of(context).colorScheme.onSurface.withOpacity(0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 14,
              backgroundColor: isStaff ? AppTheme.primaryColor : Colors.grey.shade300,
              child: Text(comment.authorName[0].toUpperCase(),
                  style: TextStyle(fontSize: 12, color: isStaff ? Colors.white : Colors.black87))),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(comment.authorName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(timeago.format(comment.createdAt), style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
          ])),
          if (isStaff) Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
            child: Text(comment.authorRole.toUpperCase(), style: const TextStyle(fontSize: 9, color: AppTheme.primaryColor, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(comment.content, style: TextStyle(fontSize: 13, height: 1.5, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.85))),
      ]),
    );
  }
}

class _CommentInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSubmit;
  const _CommentInput({required this.controller, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 12, right: 8, top: 8, bottom: MediaQuery.of(context).viewInsets.bottom + 8),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1))),
      ),
      child: Row(children: [
        Expanded(child: TextField(
          controller: controller,
          minLines: 1, maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Write a reply...',
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
            isDense: true,
          ),
        )),
        const SizedBox(width: 8),
        IconButton(
          onPressed: onSubmit,
          icon: const Icon(Icons.send_rounded),
          style: IconButton.styleFrom(backgroundColor: AppTheme.primaryColor, foregroundColor: Colors.white),
        ),
      ]),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../blocs/ticket/ticket_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class CreateTicketPage extends StatefulWidget {
  const CreateTicketPage({super.key});
  @override
  State<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends State<CreateTicketPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _category = 'IT Support';
  String _priority = AppConstants.priorityMedium;
  final List<String> _attachmentPaths = [];
  final _picker = ImagePicker();

  final List<String> _categories = ['IT Support', 'Network', 'Hardware', 'Software', 'Account', 'Other'];

  @override
  void dispose() { _titleCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<TicketBloc>().add(TicketCreateRequested(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        category: _category,
        priority: _priority,
        attachmentPaths: _attachmentPaths.isNotEmpty ? _attachmentPaths : null,
      ));
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(source: source);
    if (file != null) setState(() => _attachmentPaths.add(file.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Ticket')),
      body: BlocConsumer<TicketBloc, TicketState>(
        listener: (context, state) {
          if (state is TicketCreated) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Ticket submitted successfully!'),
              backgroundColor: AppTheme.successColor,
            ));
            context.pop();
          } else if (state is TicketError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.message), backgroundColor: AppTheme.dangerColor,
            ));
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppTextField(
                  controller: _titleCtrl,
                  label: 'Ticket Title *',
                  hint: 'Briefly describe the issue',
                  prefixIcon: Icons.title,
                  validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _descCtrl,
                  label: 'Description *',
                  hint: 'Provide details about the issue...',
                  maxLines: 5,
                  prefixIcon: Icons.description_outlined,
                  validator: (v) => v == null || v.isEmpty ? 'Description is required' : null,
                ),
                const SizedBox(height: 16),
                const Text('Category *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const SizedBox(height: 16),
                const Text('Priority *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Row(children: [AppConstants.priorityLow, AppConstants.priorityMedium, AppConstants.priorityHigh, AppConstants.priorityCritical].map((p) {
                  final selected = _priority == p;
                  Color color;
                  switch (p) {
                    case AppConstants.priorityCritical: color = AppTheme.dangerColor; break;
                    case AppConstants.priorityHigh: color = AppTheme.warningColor; break;
                    case AppConstants.priorityMedium: color = AppTheme.primaryColor; break;
                    default: color = Colors.grey;
                  }
                  return Expanded(child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: () => setState(() => _priority = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? color : color.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: selected ? color : color.withOpacity(0.2)),
                        ),
                        child: Text(p.toUpperCase(), textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : color)),
                      ),
                    ),
                  ));
                }).toList()),
                const SizedBox(height: 20),
                const Text('Attachments', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                if (_attachmentPaths.isNotEmpty) ...[
                  Wrap(spacing: 8, runSpacing: 8, children: _attachmentPaths.asMap().entries.map((e) =>
                      Chip(
                        label: Text('File ${e.key + 1}', style: const TextStyle(fontSize: 12)),
                        deleteIcon: const Icon(Icons.close, size: 14),
                        onDeleted: () => setState(() => _attachmentPaths.removeAt(e.key)),
                      )).toList()),
                  const SizedBox(height: 8),
                ],
                Row(children: [
                  Expanded(child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: const Text('Camera'),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text('Gallery'),
                  )),
                ]),
                const SizedBox(height: 32),
                AppButton(label: 'Submit Ticket', onPressed: _submit, isLoading: state is TicketLoading),
                const SizedBox(height: 16),
              ]),
            ),
          );
        },
      ),
    );
  }
}

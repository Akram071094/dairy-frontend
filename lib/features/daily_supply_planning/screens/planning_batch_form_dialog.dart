import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';

class PlanningBatchFormDialog extends StatefulWidget {
  final DateTime? initialDate;
  final String? initialSession;
  final Future<void> Function(DateTime date, String session, String? notes) onSubmit;

  const PlanningBatchFormDialog({
    super.key,
    this.initialDate,
    this.initialSession,
    required this.onSubmit,
  });

  @override
  State<PlanningBatchFormDialog> createState() => _PlanningBatchFormDialogState();
}

class _PlanningBatchFormDialogState extends State<PlanningBatchFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _notesController;
  DateTime _planningDate = DateTime.now();
  String _planningSession = 'morning';
  bool _isLoading = false;

  final List<String> _sessions = ['morning', 'evening', 'both'];

  @override
  void initState() {
    super.initState();
    _planningDate = widget.initialDate ?? DateTime.now();
    _planningSession = widget.initialSession ?? 'morning';
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _planningDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF6EDC9E),
            surface: Color(0xFF1A241F),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _planningDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      await widget.onSubmit(_planningDate, _planningSession, _notesController.text.isEmpty ? null : _notesController.text);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: scSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 640),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(
                widget.initialDate == null ? 'Generate Planning Batch' : 'Edit Planning Batch',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              scLabel('Planning Date'),
              const SizedBox(height: 8),
              scPicker(
                label: scDateOnly(_planningDate),
                icon: Icons.calendar_today,
                onTap: () => _pickDate(context),
              ),
              const SizedBox(height: 16),
              scLabel('Planning Session'),
              const SizedBox(height: 8),
              scOptionField<String>(
                label: _planningSession,
                icon: Icons.schedule,
                onTap: () async {
                  final selected = await scShowOptions<String>(
                    context: context,
                    title: 'Planning Session',
                    options: _sessions,
                    labelOf: (v) => v,
                    selected: _planningSession,
                  );
                  if (selected != null) setState(() => _planningSession = selected);
                },
              ),
              const SizedBox(height: 16),
              scLabel('Notes'),
              const SizedBox(height: 8),
              scTextField(
                controller: _notesController,
                hint: 'Optional notes about this planning batch',
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              scDialogActions(
                context: context,
                onSave: () => _submit(),
                saving: _isLoading,
                saveLabel: widget.initialDate == null ? 'Generate' : 'Save',
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

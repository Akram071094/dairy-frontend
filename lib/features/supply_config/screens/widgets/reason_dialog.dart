import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';

class ReasonDialog extends StatefulWidget {
  final String title;
  final String label;
  final String hint;
  final String actionLabel;

  const ReasonDialog({
    super.key,
    required this.title,
    required this.label,
    required this.hint,
    this.actionLabel = 'Confirm',
  });

  @override
  State<ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<ReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: scSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              scLabel(widget.label),
              const SizedBox(height: 8),
              scTextField(
                controller: _controller,
                hint: widget.hint,
                maxLines: 2,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'This field is required' : null,
              ),
              const SizedBox(height: 28),
              scDialogActions(
                context: context,
                onSave: _submit,
                saving: false,
                saveLabel: widget.actionLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

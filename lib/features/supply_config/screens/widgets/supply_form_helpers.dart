import 'package:flutter/material.dart';

const scGreen = Color(0xFF6EDC9E);
const scSurface = Color(0xFF131A17);
const scField = Color(0xFF1A241F);
const scBorder = Color(0xFF1A241F);
const scMuted = Color(0xFF5A6F62);
const scSubtext = Color(0xFF7A9386);
const scError = Color(0xFFD9534F);
const scGold = Color(0xFFFFB300);

String scDateOnly(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Widget scLabel(String text) {
  return Text(
    text,
    style: const TextStyle(color: scSubtext, fontSize: 13, fontWeight: FontWeight.w500),
  );
}

Widget scTextField({
  required TextEditingController controller,
  required String hint,
  int maxLines = 1,
  String? Function(String?)? validator,
  TextInputType? keyboardType,
  Widget? suffixIcon,
}) {
  return TextFormField(
    controller: controller,
    style: const TextStyle(color: Colors.white),
    maxLines: maxLines,
    keyboardType: keyboardType,
    validator: validator,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: scMuted),
      filled: true,
      fillColor: scField,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: scBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: scBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: scGreen, width: 1.5),
      ),
    ),
  );
}

Widget scPicker({
  required String label,
  required IconData icon,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: scField,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: scGreen, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
  );
}

Future<T?> scShowOptions<T>({
  required BuildContext context,
  required String title,
  required List<T> options,
  required String Function(T) labelOf,
  T? selected,
}) async {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: scSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (ctx, i) {
                final option = options[i];
                final isSelected = option == selected;
                return ListTile(
                  title: Text(
                    labelOf(option),
                    style: TextStyle(color: isSelected ? scGreen : Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: isSelected ? const Icon(Icons.check, color: scGreen, size: 20) : null,
                  onTap: () => Navigator.of(sheetContext).pop(option),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

Widget scOptionField<T>({
  required String label,
  required IconData icon,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: scField,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: scGreen, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.expand_more, color: scGreen, size: 20),
        ],
      ),
    ),
  );
}

Widget scDialogActions({
  required BuildContext context,
  required VoidCallback onSave,
  required bool saving,
  required String saveLabel,
}) {
  return Wrap(
    alignment: WrapAlignment.end,
    spacing: 16,
    children: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel', style: TextStyle(color: scSubtext)),
      ),
      SizedBox(
        height: 48,
        child: ElevatedButton(
          onPressed: saving ? null : onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: scGreen,
            foregroundColor: const Color(0xFF0F1513),
            disabledBackgroundColor: scMuted,
          ),
          child: saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0F1513)),
                )
              : Text(saveLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ),
    ],
  );
}

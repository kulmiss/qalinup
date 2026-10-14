import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

class SetOptionsDialog extends StatefulWidget {
  final String initialVisibleTo;
  final String initialEditableBy;
  final Function(String visibleTo, String editableBy) onOptionsChanged;
  final VoidCallback onDelete;

  const SetOptionsDialog({
    super.key,
    required this.initialVisibleTo,
    required this.initialEditableBy,
    required this.onOptionsChanged,
    required this.onDelete,
  });

  @override
  State<SetOptionsDialog> createState() => _SetOptionsDialogState();
}

class _SetOptionsDialogState extends State<SetOptionsDialog> {
  late String _visibleTo;
  late String _editableBy;

  @override
  void initState() {
    super.initState();
    _visibleTo = widget.initialVisibleTo;
    _editableBy = widget.initialEditableBy;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    const brandColor = Color(0xFF1F1D8B);

    return Dialog(
      backgroundColor: theme.cardColor,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      // Ensures the dialog expands nicely across the screen width with good margins
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480), // Prevents it from getting too wide on tablets/web
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dialog Title Header with Icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (isDarkMode ? Colors.white : brandColor).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        color: isDarkMode ? Colors.white70 : brandColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        tr('Set Options'),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Visible to Section
                Row(
                  children: [
                    Icon(Icons.visibility_outlined, size: 18, color: theme.hintColor),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        tr('Visible to'),
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _visibleTo,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: ['Everyone', 'People with a password', 'Private']
                      .map((val) => DropdownMenuItem(value: val, child: Text(tr(val))))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _visibleTo = val);
                      widget.onOptionsChanged(_visibleTo, _editableBy);
                    }
                  },
                ),
                const SizedBox(height: 20),

                // Editable by Section
                Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18, color: theme.hintColor),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        tr('Editable by'),
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _editableBy,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  items: ['Just me', 'Certain people', 'Everyone']
                      .map((val) => DropdownMenuItem(value: val, child: Text(tr(val))))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _editableBy = val);
                      widget.onOptionsChanged(_visibleTo, _editableBy);
                    }
                  },
                ),
                const SizedBox(height: 24),
                Divider(color: theme.dividerColor.withValues(alpha: 0.5)),
                const SizedBox(height: 12),

                // Delete Option button
                Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context); // Close the options dialog
                      widget.onDelete(); // Trigger delete flow
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              tr('Delete Study Set'),
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Bottom Action Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDarkMode ? Colors.white24 : brandColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      tr('Done'),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

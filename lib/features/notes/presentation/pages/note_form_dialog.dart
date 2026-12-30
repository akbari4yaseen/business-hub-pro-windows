import 'package:flutter/material.dart';
import 'package:BusinessHubPro/app/localization/app_localizations.dart';

import 'package:BusinessHubPro/features/notes/data/models/note.dart';

class NoteFormDialog extends StatefulWidget {
  final Note? note;

  const NoteFormDialog({super.key, this.note});

  @override
  State<NoteFormDialog> createState() => _NoteFormDialogState();
}

class _NoteFormDialogState extends State<NoteFormDialog> {
  static const _colors = <String>[
    '#FFF3CD',
    '#D1ECF1',
    '#D4EDDA',
    '#F8D7DA',
    '#E2D9F3',
    '#EDEDED',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _detailsController;
  late String _color;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _detailsController =
        TextEditingController(text: widget.note?.details ?? '');
    _color = widget.note?.color ?? _colors.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Note(
        id: widget.note?.id,
        title: _titleController.text.trim(),
        details: _detailsController.text.trim(),
        color: _color,
        createdBy: widget.note?.createdBy,
        createdAt: widget.note?.createdAt,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isEditing = widget.note != null;

    final width = MediaQuery.sizeOf(context).width;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      title: Text('${isEditing ? loc.edit : loc.add} ${loc.note}'),
      content: SizedBox(
        width: width > 640 ? 520 : width,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  maxLength: 256,
                  decoration: InputDecoration(labelText: loc.titleLabel),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? loc.titleEmptyError
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _detailsController,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: 4000,
                  decoration: InputDecoration(labelText: loc.descriptionLabel),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? loc.titleEmptyError
                      : null,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    loc.note,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  children: _colors.map((color) {
                    final selected = color == _color;
                    return InkWell(
                      onTap: () => setState(() => _color = color),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _parseColor(color),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey.shade400,
                            width: selected ? 3 : 1,
                          ),
                        ),
                        child: selected
                            ? const Icon(Icons.check, size: 18)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(loc.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(loc.save)),
      ],
    );
  }

  Color _parseColor(String value) {
    return Color(int.parse(value.substring(1), radix: 16) | 0xFF000000);
  }
}

import 'package:flutter/material.dart';

class ChordShortcutBar extends StatelessWidget {
  final TextEditingController controller;

  const ChordShortcutBar({super.key, required this.controller});

  void _insertText(String prefix, [String suffix = '']) {
    final text = controller.text;
    final selection = controller.selection;

    if (selection.baseOffset == -1) {
      controller.text = '$text$prefix$suffix';
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length - suffix.length,
      );
      return;
    }

    final newText = text.replaceRange(
      selection.start,
      selection.end,
      '$prefix${text.substring(selection.start, selection.end)}$suffix',
    );

    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: selection.start + prefix.length + (selection.end - selection.start),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withAlpha(230), // ~0.9 opacity
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _buildButton(context, '[ ]', () => _insertText('[', ']')),
          _buildButton(context, '{ }', () => _insertText('{', '}')),
          _buildButton(context, 'Chorus', () => _insertText('{start_of_chorus}\n', '\n{end_of_chorus}\n')),
          _buildButton(context, 'Tab', () => _insertText('{sot}\n', '\n{eot}\n')),
          _buildButton(context, 'Title', () => _insertText('{title: ', '}')),
          _buildButton(context, 'Verse', () => _insertText('{section: Verse ')),
          const VerticalDivider(width: 16, indent: 8, endIndent: 8),
          _buildButton(context, 'C', () => _insertText('[C]')),
          _buildButton(context, 'G', () => _insertText('[G]')),
          _buildButton(context, 'D', () => _insertText('[D]')),
          _buildButton(context, 'Am', () => _insertText('[Am]')),
        ],
      ),
    );
  }

  Widget _buildButton(BuildContext context, String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 36),
      ),
      child: Text(label, style: const TextStyle(fontSize: 16)),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:app/features/edit_mode/widgets/chord_shortcut_bar.dart';
import 'package:app/core/parser/chordpro_parser.dart';
import 'package:app/features/live_mode/views/live_view.dart';

class EditView extends StatefulWidget {
  final String initialContent;
  final ValueChanged<String>? onSave;

  const EditView({
    super.key,
    this.initialContent = '',
    this.onSave,
  });

  @override
  State<EditView> createState() => _EditViewState();
}

class _EditViewState extends State<EditView> {
  late final TextEditingController _controller;
  bool _showPreview = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Song'),
        actions: [
          if (!isWide)
            IconButton(
              icon: Icon(_showPreview ? Icons.edit : Icons.preview),
              onPressed: () {
                setState(() {
                  _showPreview = !_showPreview;
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              widget.onSave?.call(_controller.text);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: isWide ? _buildSplitView() : _buildSingleView(),
      bottomNavigationBar: isWide || !_showPreview
          ? Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: ChordShortcutBar(controller: _controller),
            )
          : null,
    );
  }

  Widget _buildSingleView() {
    if (_showPreview) {
      return _buildPreview();
    }
    return _buildEditor();
  }

  Widget _buildSplitView() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: _buildEditor(),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 1,
          child: _buildPreview(),
        ),
      ],
    );
  }

  Widget _buildEditor() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _controller,
        maxLines: null,
        expands: true,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontFamily: 'monospace',
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'Enter ChordPro text here...',
        ),
        onChanged: (_) {
          if (MediaQuery.of(context).size.width > 800) {
            setState(() {}); // Trigger rebuild for real-time preview on wide screens
          }
        },
      ),
    );
  }

  Widget _buildPreview() {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: LiveView(
        song: ChordProParser.parse(_controller.text),
        onEdit: () {}, // No-op in preview mode
        isPreview: true, // we need to add this property to LiveView to hide its app bar and transposer
      ),
    );
  }
}

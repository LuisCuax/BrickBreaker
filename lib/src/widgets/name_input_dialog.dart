
import 'package:flutter/material.dart';

class NameInputDialog extends StatefulWidget {
  final Function(String) onNameSubmitted;

  const NameInputDialog({super.key, required this.onNameSubmitted});

  @override
  State<NameInputDialog> createState() => _NameInputDialogState();
}

class _NameInputDialogState extends State<NameInputDialog> {
  final _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enter Your Name'),
      content: TextField(
        controller: _textController,
        decoration: const InputDecoration(hintText: 'Player Name'),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (_textController.text.isNotEmpty) {
              widget.onNameSubmitted(_textController.text);
            }
          },
          child: const Text('Play'),
        ),
      ],
    );
  }
}

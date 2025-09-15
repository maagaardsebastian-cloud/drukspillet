import 'package:flutter/material.dart';

class PlayerChip extends StatelessWidget {
  final String name;
  final VoidCallback onDelete;

  const PlayerChip({super.key, required this.name, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(name),
      onDeleted: onDelete,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}

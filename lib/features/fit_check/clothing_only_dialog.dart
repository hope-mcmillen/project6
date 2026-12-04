import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/widgets/photo_placeholder.dart';

/// Asks whether the picked photo shows only clothing. Returns true only when
/// the user says yes; closing the dialog counts as no.
typedef ConfirmClothingOnly = Future<bool> Function(
  BuildContext context,
  String photoPath,
);

const clothingOnlyTitle = 'Only clothing in this photo?';
const clothingOnlyQuestion =
    'Fit Check can only review photos with no person in them, such as an '
    'outfit laid flat or on a hanger. Does this photo show only clothing?';
const clothingOnlyYes = 'Yes, only clothing';
const clothingOnlyNo = 'Choose another';

const _previewHeight = 180.0;

/// The live confirmation: a preview of the photo and a yes/no question.
Future<bool> askClothingOnly(BuildContext context, String photoPath) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(clothingOnlyTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(photoPath),
                height: _previewHeight,
                fit: BoxFit.contain,
                semanticLabel: 'The photo you picked',
                errorBuilder: (_, _, _) =>
                    const PhotoPlaceholder(height: _previewHeight),
              ),
            ),
            const SizedBox(height: 12),
            const Text(clothingOnlyQuestion),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text(clothingOnlyNo),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text(clothingOnlyYes),
        ),
      ],
    ),
  );
  return answer ?? false;
}

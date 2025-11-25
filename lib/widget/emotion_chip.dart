import 'package:flutter/material.dart';
import 'package:voicer/model/emotion.dart';

class EmotionChip extends StatelessWidget {
  final Emotion emotion;
  final bool compact;

  const EmotionChip({
    super.key,
    required this.emotion,
    this.compact = false,
  });

  Color _getEmotionColor() {
    switch (emotion.type) {
      case EmotionType.happy:
        return Colors.amber;
      case EmotionType.sad:
        return Colors.blue;
      case EmotionType.angry:
        return Colors.red;
      case EmotionType.anxious:
        return Colors.orange;
      case EmotionType.calm:
        return Colors.green;
      case EmotionType.excited:
        return Colors.purple;
      case EmotionType.neutral:
        return Colors.grey;
    }
  }

  String _getEmotionText() {
    switch (emotion.type) {
      case EmotionType.happy:
        return '행복';
      case EmotionType.sad:
        return '슬픔';
      case EmotionType.angry:
        return '화남';
      case EmotionType.anxious:
        return '불안';
      case EmotionType.calm:
        return '평온';
      case EmotionType.excited:
        return '흥분';
      case EmotionType.neutral:
        return '중립';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getEmotionColor();
    final size = compact ? 12.0 : 16.0;
    final padding = compact
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
        : const EdgeInsets.symmetric(horizontal: 12, vertical: 6);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(compact ? 12 : 20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.mood,
            size: size,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            _getEmotionText(),
            style: TextStyle(
              color: color,
              fontSize: compact ? 10 : 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}


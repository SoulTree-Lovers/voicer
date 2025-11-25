import 'package:json_annotation/json_annotation.dart';

part 'emotion.g.dart';

enum EmotionType {
  @JsonValue('HAPPY')
  happy,
  @JsonValue('SAD')
  sad,
  @JsonValue('ANGRY')
  angry,
  @JsonValue('ANXIOUS')
  anxious,
  @JsonValue('CALM')
  calm,
  @JsonValue('EXCITED')
  excited,
  @JsonValue('NEUTRAL')
  neutral,
}

@JsonSerializable()
class Emotion {
  final EmotionType type;
  final double score;
  final String? description;

  Emotion({
    required this.type,
    required this.score,
    this.description,
  });

  factory Emotion.fromJson(Map<String, dynamic> json) =>
      _$EmotionFromJson(json);
  Map<String, dynamic> toJson() => _$EmotionToJson(this);
}


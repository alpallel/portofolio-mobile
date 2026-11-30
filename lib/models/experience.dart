import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Portfolio experience synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    this.category = 'full-time',
    this.thumbnail = '',
    this.organization = '',
    this.startedAtString = '',
    this.endedAtString = '',
    this.id,
    this.categoryDisplay = '',
    this.isOngoing = false,
    this.likesCount = 0,
    this.isLiked = false,
    this.likedByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final String title;
  final String description;

  @JsonKey(defaultValue: 'full-time')
  final String category;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;

  @JsonKey(defaultValue: '')
  final String thumbnail;

  @JsonKey(defaultValue: '')
  final String organization;

  @JsonKey(defaultValue: '')
  final String startedAtString;

  @JsonKey(defaultValue: '')
  final String endedAtString;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int likesCount;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isLiked;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String likedByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}

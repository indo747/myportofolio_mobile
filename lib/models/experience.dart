import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// One experience entry in the shape ExperienceSerializer returns it.
@JsonSerializable(fieldRename: FieldRename.snake, dateTimeUtc: true)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    required this.category,
    this.thumbnail = '',
    this.endedAt,
    this.id,
    this.startedAt,
    this.categoryDisplay = '',
    this.isOngoing = true,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  // Django assigns both, so an entry built from the form leaves them null
  @JsonKey(includeToJson: false)
  final String? id;

  @JsonKey(includeToJson: false)
  final DateTime? startedAt;

  final String title;
  final String description;

  // the stored choice key, not the label, the same six values as the dropdown
  final String category;

  // URLField(blank=True, null=True), so the API may send null instead of ''
  final String thumbnail;

  final DateTime? endedAt;

  // everything below is read only on the server, sending it back is pointless
  @JsonKey(includeToJson: false)
  final String categoryDisplay;

  @JsonKey(includeToJson: false)
  final bool isOngoing;

  @JsonKey(includeToJson: false)
  final int starCount;

  @JsonKey(includeToJson: false)
  final bool isStarred;

  // the serializer joins the usernames with ', ', so this arrives as one string
  @JsonKey(includeToJson: false)
  final String starredByNames;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}

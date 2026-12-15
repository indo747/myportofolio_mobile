import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

// started_at and ended_at are DateField on Django, not DateTimeField, and DRF
// rejects a full timestamp there, so only the date part goes back
String _dateToJson(DateTime value) => value.toIso8601String().split('T').first;

String? _endDateToJson(DateTime? value) =>
    value?.toIso8601String().split('T').first;

/// One education entry in the shape EducationSerializer returns it.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  const Education({
    required this.degree,
    required this.institution,
    required this.level,
    required this.startedAt,
    this.description = '',
    this.endedAt,
    this.id,
    this.levelDisplay = '',
    this.isCurrent = true,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  // Django assigns the id, so an entry built from the form leaves it null
  @JsonKey(includeToJson: false)
  final String? id;

  final String degree;
  final String institution;

  // the stored choice key, not the label, the same three values as the dropdown
  final String level;

  final String description;

  @JsonKey(toJson: _dateToJson)
  final DateTime startedAt;

  @JsonKey(toJson: _endDateToJson)
  final DateTime? endedAt;

  // everything below is read only on the server, sending it back is pointless
  @JsonKey(includeToJson: false)
  final String levelDisplay;

  @JsonKey(includeToJson: false)
  final bool isCurrent;

  @JsonKey(includeToJson: false)
  final int starCount;

  @JsonKey(includeToJson: false)
  final bool isStarred;

  // the serializer joins the usernames with ', ', so this arrives as one string
  @JsonKey(includeToJson: false)
  final String starredByNames;

  Map<String, dynamic> toJson() => _$EducationToJson(this);
}

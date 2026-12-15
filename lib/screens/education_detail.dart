import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailPage extends StatelessWidget {
  const EducationDetailPage({required this.education, super.key});

  final Education education;

  // both fields are a DateField, so the ISO prefix is already the whole value
  String _date(DateTime? value) =>
      value == null ? 'unknown' : value.toIso8601String().split('T').first;

  @override
  Widget build(BuildContext context) {
    final period = education.isCurrent
        ? '${_date(education.startedAt)} until now'
        : '${_date(education.startedAt)} to ${_date(education.endedAt)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(education.degree),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              education.degree,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(education.institution),
            Text(education.levelDisplay),
            Text(period),
            const SizedBox(height: 16),
            // description is blank=True on the model, so it may be empty
            if (education.description.isNotEmpty) Text(education.description),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.star, size: 18, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${education.starCount} star(s)'),
              ],
            ),
            if (education.starredByNames.isNotEmpty)
              Text('Starred by ${education.starredByNames}'),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailPage extends StatelessWidget {
  const ExperienceDetailPage({required this.experience, super.key});

  final Experience experience;

  // no intl package in this project, and the ISO prefix is the format the form writes
  String _date(DateTime? value) => value == null
      ? 'unknown'
      : value.toLocal().toIso8601String().split('T').first;

  @override
  Widget build(BuildContext context) {
    final period = experience.isOngoing
        ? '${_date(experience.startedAt)} until now'
        : '${_date(experience.startedAt)} to ${_date(experience.endedAt)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(experience.title),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // the thumbnail is optional, so the widget only exists when there is a URL
            if (experience.thumbnail.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    experience.thumbnail,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) =>
                        const Text('The image could not be loaded.'),
                  ),
                ),
              ),
            Text(
              experience.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(experience.categoryDisplay),
            Text(period),
            const SizedBox(height: 16),
            Text(experience.description),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.star, size: 18, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${experience.starCount} star(s)'),
              ],
            ),
            if (experience.starredByNames.isNotEmpty)
              Text('Starred by ${experience.starredByNames}'),
          ],
        ),
      ),
    );
  }
}

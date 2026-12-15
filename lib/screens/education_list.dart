import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class EducationListPage extends StatefulWidget {
  const EducationListPage({super.key});

  @override
  State<EducationListPage> createState() => _EducationListPageState();
}

class _EducationListPageState extends State<EducationListPage> {
  final _searchController = TextEditingController();
  // the future lives in the state, in build it would fire again on every rebuild
  late Future<List<Education>> _educationFuture;

  @override
  void initState() {
    super.initState();
    _educationFuture = _fetch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Education>> _fetch() {
    return context.read<ApiClient>().getEducation(
      degree: _searchController.text.trim(),
    );
  }

  Future<void> _reload() async {
    final future = _fetch();
    setState(() {
      _educationFuture = future;
    });
    // the builder already draws the failure, an unguarded await would throw
    // out of the refresh gesture as an uncaught async error
    await future.catchError((Object error) => const <Education>[]);
  }

  String _errorText(Object? error) {
    if (error is! ApiException) {
      return 'Could not reach the server.\n$error';
    }
    return switch (error.statusCode) {
      401 || 403 => 'Not allowed to read this list.',
      404 => 'No education endpoint there. Check API_BASE_URL.',
      _ => 'The server answered with status ${error.statusCode}.',
    };
  }

  String _period(Education education) {
    final start = education.startedAt.year;
    return education.isCurrent
        ? '$start to present'
        : '$start to ${education.endedAt?.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Education'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (String value) => _reload(),
              decoration: InputDecoration(
                labelText: 'Search by degree',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Education>>(
              future: _educationFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _errorText(snapshot.error),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _reload,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final entries = snapshot.data ?? const <Education>[];
                if (entries.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _reload,
                    // a view that always scrolls keeps the pull gesture alive
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        // without a minimum height the message sticks to the top
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: const Center(
                            child: Text('No education found.'),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final education = entries[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.school_outlined),
                          title: Text(education.degree),
                          subtitle: Text(
                            '${education.institution}, ${_period(education)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 18,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 4),
                              Text('${education.starCount}'),
                            ],
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  EducationDetailPage(education: education),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

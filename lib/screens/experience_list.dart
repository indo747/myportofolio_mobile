import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/screens/experience_detail.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class ExperienceListPage extends StatefulWidget {
  const ExperienceListPage({super.key});

  @override
  State<ExperienceListPage> createState() => _ExperienceListPageState();
}

class _ExperienceListPageState extends State<ExperienceListPage> {
  final _searchController = TextEditingController();
  // the future lives in the state, in build it would fire again on every rebuild
  late Future<List<Experience>> _experiencesFuture;

  @override
  void initState() {
    super.initState();
    _experiencesFuture = _fetch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Experience>> _fetch() {
    return context.read<ApiClient>().getExperiences(
      title: _searchController.text.trim(),
    );
  }

  Future<void> _reload() async {
    final future = _fetch();
    setState(() {
      _experiencesFuture = future;
    });
    // the builder already draws the failure, an unguarded await would throw
    // out of the refresh gesture as an uncaught async error
    await future.catchError((Object error) => const <Experience>[]);
  }

  String _errorText(Object? error) {
    if (error is! ApiException) {
      // a socket error or a blocked preflight, that message is short enough already
      return 'Could not reach the server.\n$error';
    }
    return switch (error.statusCode) {
      401 || 403 => 'Not allowed to read this list.',
      404 => 'No experience endpoint there. Check API_BASE_URL.',
      _ => 'The server answered with status ${error.statusCode}.',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Experience'),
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
                labelText: 'Search by role',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Experience>>(
              future: _experiencesFuture,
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

                final experiences = snapshot.data ?? const <Experience>[];
                if (experiences.isEmpty) {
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
                            child: Text('No experience found.'),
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
                    itemCount: experiences.length,
                    itemBuilder: (context, index) {
                      final experience = experiences[index];
                      return Card(
                        child: ListTile(
                          leading: experience.thumbnail.isEmpty
                              ? const Icon(Icons.work_outline)
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.network(
                                    experience.thumbnail,
                                    width: 48,
                                    height: 48,
                                    fit: BoxFit.cover,
                                    // a dead link would paint a red box over the row
                                    errorBuilder: (context, error, stack) =>
                                        const Icon(Icons.broken_image),
                                  ),
                                ),
                          title: Text(experience.title),
                          subtitle: Text(
                            experience.isOngoing
                                ? '${experience.categoryDisplay}, ongoing'
                                : experience.categoryDisplay,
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
                              Text('${experience.starCount}'),
                            ],
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ExperienceDetailPage(experience: experience),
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

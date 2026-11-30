import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  // the key gives access to the form state, so validate and reset can be called
  final _formKey = GlobalKey<FormState>();
  final _endedAtController = TextEditingController();

  String _title = "";
  String _description = "";
  String _category = "full-time";
  String _thumbnail = "";
  DateTime? _endedAt;
  bool _isSubmitting = false;

  // the stored value goes to the API later, the label is only for the user
  static const Map<String, String> _categories = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  @override
  void dispose() {
    _endedAtController.dispose();
    super.dispose();
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? now,
      firstDate: DateTime(now.year - 30),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    setState(() {
      _endedAt = picked;
      // the API wants ISO, and that is also what reads unambiguously in the field
      _endedAtController.text = picked.toIso8601String().split('T').first;
    });
  }

  InputDecoration _decoration({required String label, String? hint}) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    // checked again here and not only on the way in, because the token may have
    // been revoked while the form sat open
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final auth = context.read<AuthState>();
    final apiClient = context.read<ApiClient>();
    final messenger = ScaffoldMessenger.of(context);
    final token = auth.token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await apiClient.createExperience(
        Experience(
          title: _title,
          description: _description,
          category: _category,
          thumbnail: _thumbnail,
          // a DateTime, so the generated encoder writes a full ISO timestamp.
          // ended_at is a DateTimeField and DRF rejects a date only string.
          endedAt: _endedAt,
        ),
        token: token,
      );
      if (!mounted) return;
      _showSaved();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        // the server does not know this token any more, so the session restarts
        await auth.logout();
        messenger.showSnackBar(
          const SnackBar(
            content: Text("Session expired, please log in again."),
          ),
        );
        return;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error.statusCode == 403
                ? "This account may not add an experience."
                : "Could not save, the server answered ${error.statusCode}.",
          ),
        ),
      );
    } catch (error) {
      // an unreachable backend throws ClientException, not ApiException
      messenger.showSnackBar(
        const SnackBar(content: Text("Cannot reach the server.")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSaved() {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Experience added!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Role: $_title'),
                Text('Description: $_description'),
                Text('Type of work: ${_categories[_category]}'),
                Text('Image URL: $_thumbnail'),
                Text(
                  'End date: ${_endedAtController.text.isEmpty ? "ongoing" : _endedAtController.text}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(context);
                _formKey.currentState!.reset();
                // reset does not touch a controller, so clear it by hand
                _endedAtController.clear();
                setState(() {
                  _endedAt = null;
                  _category = 'full-time';
                });
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Experience Form')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _decoration(
                    label: "Role",
                    hint: "Example: IT Consultant",
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _title = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Enter a role.";
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 5,
                  decoration: _decoration(
                    label: "Description",
                    hint: "What you did and what you took from it",
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _description = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Enter a description.";
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: _decoration(label: "Type of work"),
                  // initialValue, because value has been deprecated since 3.35
                  initialValue: _category,
                  items: _categories.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _category = newValue!;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _decoration(
                    label: "Image URL",
                    hint: "https://example.com/logo.png (optional)",
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _thumbnail = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final uri = Uri.tryParse(value.trim());
                    // the Django URLField only accepts http and https, so reject the rest here
                    if (uri == null ||
                        !uri.isAbsolute ||
                        !(uri.scheme == 'http' || uri.scheme == 'https')) {
                      return "Enter a full http or https address.";
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _endedAtController,
                  // read only, so the date can only come from the picker and is always valid
                  readOnly: true,
                  onTap: _pickEndDate,
                  decoration: _decoration(
                    label: "End date",
                    hint: "Leave empty if still ongoing",
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.indigo),
                    ),
                    // disabled while the request runs, so a double tap cannot post twice
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "Save",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

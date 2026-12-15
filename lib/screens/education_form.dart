import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _startedAtController = TextEditingController();
  final _endedAtController = TextEditingController();

  String _degree = "";
  String _institution = "";
  String _level = "bachelor";
  String _description = "";
  DateTime? _startedAt;
  DateTime? _endedAt;
  bool _isSubmitting = false;

  // mirrors Education.LEVEL_CHOICES on the Django side, key stored, label shown
  static const Map<String, String> _levels = {
    'bachelor': 'Bachelor',
    'master': 'Master',
    'exchange': 'Exchange Semester',
  };

  // both dates are DateField, so a date only string is what the backend wants
  static const int _maxLength = 255;

  @override
  void dispose() {
    _startedAtController.dispose();
    _endedAtController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final current = isStart ? _startedAt : _endedAt;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 50),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    setState(() {
      final text = picked.toIso8601String().split('T').first;
      if (isStart) {
        _startedAt = picked;
        _startedAtController.text = text;
      } else {
        _endedAt = picked;
        _endedAtController.text = text;
      }
    });
    // the end date rule depends on the other field, so both are checked again
    _formKey.currentState?.validate();
  }

  InputDecoration _decoration({required String label, String? hint}) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  String? _validateText(String? value, String what) {
    if (value == null || value.trim().isEmpty) return "Enter $what.";
    if (value.trim().length > _maxLength) {
      return "$_maxLength characters at most.";
    }
    return null;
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
      await apiClient.createEducation(
        Education(
          degree: _degree,
          institution: _institution,
          level: _level,
          description: _description,
          // the validator above rejects an empty start date, so this is set
          startedAt: _startedAt!,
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
                ? "This account may not add an education entry."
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
          title: const Text('Education added!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Degree: $_degree'),
                Text('Institution: $_institution'),
                Text('Level: ${_levels[_level]}'),
                Text(
                  'Description: ${_description.isEmpty ? "none" : _description}',
                ),
                Text('Start date: ${_startedAtController.text}'),
                Text(
                  'End date: ${_endedAtController.text.isEmpty ? "ongoing" : _endedAtController.text}',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.pop(context);
                _formKey.currentState!.reset();
                // reset leaves the controllers alone, so clear them by hand
                _startedAtController.clear();
                _endedAtController.clear();
                setState(() {
                  _startedAt = null;
                  _endedAt = null;
                  _level = 'bachelor';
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
        title: const Center(child: Text('Add Education Form')),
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
                    label: "Degree",
                    hint: "Example: MSc Computer Science",
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _degree = value!;
                    });
                  },
                  validator: (String? value) =>
                      _validateText(value, "a degree"),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: _decoration(
                    label: "Institution",
                    hint: "Example: TU Darmstadt",
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _institution = value!;
                    });
                  },
                  validator: (String? value) =>
                      _validateText(value, "an institution"),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: _decoration(label: "Level"),
                  // initialValue, because value has been deprecated since 3.35
                  initialValue: _level,
                  items: _levels.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _level = newValue!;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 3,
                  decoration: _decoration(
                    label: "Description",
                    hint: "Focus, thesis or anything else worth mentioning",
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _description = value!;
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _startedAtController,
                  // read only, so the value can only come from the picker
                  readOnly: true,
                  onTap: () => _pickDate(isStart: true),
                  decoration: _decoration(
                    label: "Start date",
                    hint: "Tap to pick a date",
                  ),
                  validator: (String? value) {
                    if (_startedAt == null) return "Pick a start date.";
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: _endedAtController,
                  readOnly: true,
                  onTap: () => _pickDate(isStart: false),
                  decoration: _decoration(
                    label: "End date",
                    hint: "Leave empty if still ongoing",
                  ),
                  validator: (String? value) {
                    final start = _startedAt;
                    final end = _endedAt;
                    if (start == null || end == null) return null;
                    if (end.isBefore(start)) {
                      return "End date can't be before the start date.";
                    }
                    return null;
                  },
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

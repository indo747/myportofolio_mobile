import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  String _username = "";
  String _password = "";
  bool _isSubmitting = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    // taken before the request, so no BuildContext has to survive the await
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await context.read<AuthState>().login(_username, _password);
      // true is what the guard waits for before it continues
      navigator.pop(true);
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error.statusCode == 400
                ? "Wrong username or password."
                : "Login failed with status ${error.statusCode}.",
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

  InputDecoration _decoration(String label) => InputDecoration(
    hintText: label,
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                decoration: _decoration("Username"),
                onChanged: (String value) => _username = value,
                validator: (String? value) =>
                    value == null || value.trim().isEmpty
                    ? "Enter a username."
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                obscureText: true,
                decoration: _decoration("Password"),
                onChanged: (String value) => _password = value,
                validator: (String? value) =>
                    value == null || value.isEmpty ? "Enter a password." : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(Colors.indigo),
                ),
                // disabled while the request runs, so a double tap cannot send twice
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
                        "Login",
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

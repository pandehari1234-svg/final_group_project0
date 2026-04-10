import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_controller.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final TextEditingController _pinController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppController controller = context.watch<AppController>();
    final bool pinAvailable =
        controller.settings.pinCode != null && controller.settings.pinCode!.isNotEmpty;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.lock, size: 40),
                  const SizedBox(height: 10),
                  Text('App Locked', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text('Unlock using PIN.'),
                  const SizedBox(height: 8),
                  if (pinAvailable) ...<Widget>[
                    TextField(
                      controller: _pinController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'PIN'),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () {
                        final bool ok =
                            controller.unlockWithPin(_pinController.text.trim());
                        if (ok) {
                          widget.onUnlocked();
                        } else {
                          setState(() {
                            _error = 'Invalid PIN.';
                          });
                        }
                      },
                      child: const Text('Unlock with PIN'),
                    ),
                  ],
                  if (!pinAvailable)
                    Text(
                      'No unlock method is currently available. Set a PIN in Privacy & Security.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

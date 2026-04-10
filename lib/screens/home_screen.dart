import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_controller.dart';
import '../utils/app_formatters.dart';
import '../widgets/conflict_banner.dart';
import '../widgets/dashboard_countdown_card.dart';
import '../widgets/quick_actions_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;

  Future<void> _runQuickAction(
    BuildContext context,
    Future<bool> Function() action,
    String success,
  ) async {
    final bool ok = await action();
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? success : 'Action failed. Check permissions.'),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (BuildContext context, AppController controller, Widget? child) {
        final next = controller.nextScheduleOccurrence();
        final List<String> conflicts = controller.conflictMessages();
        final List<String> suggestions = controller.smartSuggestions();
        final String languageCode = controller.settings.languageCode;
        final bool supportsPhoneSoundControl = controller.supportsPhoneSoundControl;

        final Duration countdown = next == null
            ? Duration.zero
            : next.start.difference(DateTime.now());

        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            DashboardCountdownCard(
              title: 'Meeting Countdown',
              countdown: AppFormatters.countdown(countdown),
              subtitle: next == null
                  ? 'No upcoming schedules'
                  : 'Next: ${next.schedule.title} at ${AppFormatters.time(next.start, languageCode)}',
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.upcoming),
                title: const Text('Next Scheduled Silence'),
                subtitle: Text(
                  next == null
                      ? 'No events in next 90 days'
                      : '${next.schedule.mode.name.toUpperCase()} from ${AppFormatters.dateTime(next.start, languageCode)}',
                ),
              ),
            ),
            const SizedBox(height: 12),
            QuickActionsPanel(
              onSilent30: supportsPhoneSoundControl
                  ? () => _runQuickAction(
                        context,
                        controller.runQuickActionSilence30Minutes,
                        'Silent mode active for 30 minutes.',
                      )
                  : null,
              onVibrate60: supportsPhoneSoundControl
                  ? () => _runQuickAction(
                        context,
                        controller.runQuickActionVibrate1Hour,
                        'Vibrate mode active for 1 hour.',
                      )
                  : null,
              onUntilNext: supportsPhoneSoundControl
                  ? () => _runQuickAction(
                        context,
                        controller.runQuickActionUntilNextMeeting,
                        'Silent mode active until next meeting.',
                      )
                  : null,
            ),
            if (!supportsPhoneSoundControl) ...<Widget>[
              const SizedBox(height: 8),
              Card(
                color: Theme.of(context).colorScheme.surfaceContainer,
                child: const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Phone sound automation is unavailable on this platform.'),
                  subtitle: Text('Use an Android device for automatic silent/vibrate switching.'),
                ),
              ),
            ],
            if (controller.quickActionActiveUntil != null) ...<Widget>[
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.timer_outlined),
                  title: Text(controller.quickActionLabel ?? 'Quick Action Active'),
                  subtitle: Text(
                    'Until ${AppFormatters.time(controller.quickActionActiveUntil!, languageCode)}',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            ConflictBanner(conflicts: conflicts),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Smart Suggestions (Local Only)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    for (final String suggestion in suggestions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text('• '),
                            Expanded(child: Text(suggestion)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

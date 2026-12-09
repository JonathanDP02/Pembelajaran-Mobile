import 'dart:async';
import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

import 'security/app_logger.dart';

const _firebaseTelemetryEnabled = bool.fromEnvironment(
  'ENABLE_FIREBASE_TELEMETRY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_firebaseTelemetryEnabled) {
    await Firebase.initializeApp();
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
      return true;
    };
  }
  runApp(const MyApp(telemetryEnabled: _firebaseTelemetryEnabled));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.telemetryEnabled});

  final bool telemetryEnabled;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beta Minggu 14',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: BetaMonitoringPage(telemetryEnabled: telemetryEnabled),
    );
  }
}

class BetaMonitoringPage extends StatefulWidget {
  const BetaMonitoringPage({super.key, required this.telemetryEnabled});

  final bool telemetryEnabled;

  @override
  State<BetaMonitoringPage> createState() => _BetaMonitoringPageState();
}

class _BetaMonitoringPageState extends State<BetaMonitoringPage> {
  Future<void> _sendFeedbackEvent() async {
    await _runTelemetry(
      () => FirebaseAnalytics.instance.logEvent(
        name: 'beta_feedback_sent',
        parameters: const {'screen_name': 'home'},
      ),
      'Event Analytics uji terkirim.',
    );
  }

  Future<void> _sendNonFatalTestError() async {
    await _runTelemetry(
      () => FirebaseCrashlytics.instance.recordError(
        StateError('Non-fatal beta telemetry test'),
        StackTrace.current,
        reason: 'Manual beta telemetry verification',
      ),
      'Error non-fatal uji terkirim.',
    );
  }

  Future<void> _runTelemetry(
    Future<void> Function() send,
    String successMessage,
  ) async {
    try {
      await send();
      if (mounted) {
        _showMessage(successMessage);
      }
    } on FirebaseException {
      logAppEvent(AppLogEvent.telemetryDeliveryFailed);
      if (mounted) {
        _showMessage('Pengiriman telemetry gagal. Silakan coba kembali.');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Monitoring Beta')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                widget.telemetryEnabled
                    ? Icons.monitor_heart_outlined
                    : Icons.cloud_off_outlined,
                size: 56,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                widget.telemetryEnabled
                    ? 'Firebase telemetry aktif'
                    : 'Firebase belum dikonfigurasi',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                widget.telemetryEnabled
                    ? 'Kirim hanya event uji yang tidak berisi data pribadi.'
                    : 'Tidak ada event atau laporan yang dikirim. '
                          'Konfigurasikan Firebase untuk mengaktifkan uji.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: widget.telemetryEnabled ? _sendFeedbackEvent : null,
                icon: const Icon(Icons.send_outlined),
                label: const Text('Uji event Analytics (beta_feedback_sent)'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: widget.telemetryEnabled
                    ? _sendNonFatalTestError
                    : null,
                icon: const Icon(Icons.bug_report_outlined),
                label: const Text('Kirim error non-fatal uji'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Event: beta_feedback_sent · Parameter: screen_name=home\n'
                'Error uji berisi pesan statis, tanpa data tester.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Uji crash fatal hanya dengan prosedur resmi pada perangkat uji.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

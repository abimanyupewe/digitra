import 'package:material_ui/material_ui.dart';

import 'package:digitra/platform/usage_permission_channel.dart';
import 'package:digitra/src/rust/api/simple.dart';
import 'package:digitra/src/rust/frb_generated.dart';

Future<void> main() async {
  await RustLib.init();
  final greeting = greet(name: 'Digitra');
  runApp(MyApp(greeting: greeting));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digitra',
      home: Phase0Check(greeting: greeting),
    );
  }
}

class Phase0Check extends StatefulWidget {
  const Phase0Check({super.key, required this.greeting});

  final String greeting;

  @override
  State<Phase0Check> createState() => _Phase0CheckState();
}

class _Phase0CheckState extends State<Phase0Check> {
  final _channel = UsagePermissionChannel();
  String _permission = 'Belum dicek';

  Future<void> _checkPermission() async {
    final granted = await _channel.checkUsagePermission();
    setState(() => _permission = granted ? 'Granted' : 'Not granted');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Digitra')),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Text('Phase 0 bridge check\n${widget.greeting}'),
            const SizedBox(height: 16),
            Text('Usage Access: $_permission'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _checkPermission,
              child: const Text('Check Usage Access'),
            ),
            TextButton(
              onPressed: _channel.openUsageSettings,
              child: const Text('Open Usage Settings'),
            ),
          ],
        ),
      ),
    );
  }
}

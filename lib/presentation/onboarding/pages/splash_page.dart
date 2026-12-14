import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Digitra',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: AppSpacing.xxl),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

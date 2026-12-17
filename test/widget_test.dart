import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: App()));
}

class AppSmokeTest extends StatelessWidget {
  const AppSmokeTest({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('أكاديمية تدريب كرة القدم'))),
    );
  }
}

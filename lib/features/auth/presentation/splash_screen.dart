import 'package:flutter/material.dart';

import '../../../shared/widgets/loading_view.dart';

/// Shown briefly while the router waits to learn whether a session is
/// already stored in secure storage.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: LoadingView());
  }
}

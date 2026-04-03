import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../states/auth_state.dart';
import 'app_scaffold.dart';

class ProtectedRoute extends StatelessWidget {
  final Widget Function(BuildContext context) builder;
  final String? title;

  const ProtectedRoute({
    required this.builder,
    this.title,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthState>(
      builder: (context, authState, _) {
        if (!authState.isLoggedIn) {
          Future.microtask(() {
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (_) => false);
            }
          });
          return const SizedBox.shrink();
        }
        return AppScaffold(
          title: title,
          body: builder(context),
        );
      },
    );
  }
}

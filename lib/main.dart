import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'states/auth_state.dart';
import 'states/polls_state.dart';
import 'ui/app_scaffold.dart';
import 'ui/login_page.dart';
import 'ui/signup_page.dart';
import 'ui/polls_page.dart';
import 'ui/poll_detail_page.dart';
import 'ui/poll_edit_page.dart';

void main() {
  Intl.defaultLocale = 'fr_FR';
  initializeDateFormatting();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthState(),
        ),
        ChangeNotifierProxyProvider<AuthState, PollsState>(
          create: (_) => PollsState(),
          update: (_, authState, pollsState) =>
              pollsState!..setAuthToken(authState.token),
        ),
      ],
      child: MaterialApp(
        title: 'Event Poll',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        supportedLocales: const [Locale('fr')],
        locale: const Locale('fr'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        initialRoute: '/login',
        routes: {
          '/polls': (context) => const AppScaffold(
                title: 'Événements',
                body: PollsPage(),
              ),
          '/polls/create': (context) => const AppScaffold(
                title: 'Ajouter un événement',
                body: PollEditPage(),
              ),
          '/polls/detail': (context) => const AppScaffold(
                title: 'Événement',
                body: PollDetailPage(),
              ),
          '/polls/update': (context) => const AppScaffold(
                title: 'Modifier un événement',
                body: Placeholder(child: Center(child: Text('POLLS_UPDATE'))),
              ),
          '/login': (context) => const AppScaffold(
                title: 'Connexion',
                body: LoginPage(),
              ),
          '/signup': (context) => const AppScaffold(
                title: 'Inscription',
                body: SignupPage(),
              ),
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../states/auth_state.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    this.title,
    this.body,
    super.key,
  });

  final String? title;
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? 'Event Poll'),
        centerTitle: true,
        actions: [
          Consumer<AuthState>(
            builder: (context, authState, _) {
              if (!authState.isLoggedIn) {
                return const SizedBox.shrink();
              }
              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'create') {
                    Navigator.pushNamed(context, '/polls/create');
                  } else if (value == 'logout') {
                    context.read<AuthState>().logout();
                    Navigator.pushNamedAndRemoveUntil(
                        context, '/login', (_) => false);
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'create',
                    child: Row(
                      children: [
                        Icon(Icons.add),
                        SizedBox(width: 8),
                        Text('Ajouter un sondage'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout),
                        SizedBox(width: 8),
                        Text('Déconnexion'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: Consumer<AuthState>(
        builder: (context, authState, _) {
          return Drawer(
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                DrawerHeader(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (authState.isLoggedIn) ...[
                        CircleAvatar(
                          child: Text(
                            authState.currentUser!.username[0].toUpperCase(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          authState.currentUser!.username,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (authState.currentUser!.isAdmin)
                          const Text(
                            'Administrateur',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                      ] else
                        const Text(
                          'Connectez-vous pour vous inscrire à un événement !',
                        ),
                    ],
                  ),
                ),
                if (!authState.isLoggedIn) ...[
                  ListTile(
                    leading: const Icon(Icons.login),
                    title: const Text('Connexion'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/login', (_) => false);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.person_add),
                    title: const Text('Inscription'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/signup', (_) => false);
                    },
                  ),
                ] else ...[
                  ListTile(
                    leading: const Icon(Icons.event),
                    title: const Text('Événements'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/polls', (_) => false);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Déconnexion'),
                    onTap: () {
                      context.read<AuthState>().logout();
                      Navigator.pop(context);
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/login', (_) => false);
                    },
                  ),
                ],
              ],
            ),
          );
        },
      ),
      body: SizedBox.expand(
        child: body,
      ),
    );
  }
}

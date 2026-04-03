import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/poll.dart';
import '../states/polls_state.dart';

class PollDetailPage extends StatefulWidget {
  const PollDetailPage({super.key});

  @override
  State<PollDetailPage> createState() => _PollDetailPageState();
}

class _PollDetailPageState extends State<PollDetailPage> {
  Poll? _poll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _poll = ModalRoute.of(context)?.settings.arguments as Poll?;
  }

  @override
  Widget build(BuildContext context) {
    if (_poll == null) {
      return const Center(child: Text('Sondage non trouvé'));
    }

    final theme = Theme.of(context);
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm', 'fr');

    return Consumer<PollsState>(
      builder: (context, pollsState, _) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _poll!.title,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Créé le ${dateFormatter.format(_poll!.createdAt)}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Text(
                  _poll!.description,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                Text(
                  'Votes',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                ..._poll!.choices.map((choice) {
                  final totalVotes = _poll!.choices
                      .fold<int>(0, (sum, c) => sum + c.voteCount);
                  final percentage = totalVotes > 0
                      ? (choice.voteCount / totalVotes * 100)
                      : 0.0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              choice.label,
                              style: theme.textTheme.bodyMedium,
                            ),
                            Text(
                              '${choice.voteCount}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: percentage / 100,
                            minHeight: 8,
                            backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

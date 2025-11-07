import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../brick_breaker.dart';

class Leaderboard extends StatefulWidget {
  const Leaderboard({super.key, required this.game});

  final BrickBreaker game;

  @override
  State<Leaderboard> createState() => _LeaderboardState();
}

class _LeaderboardState extends State<Leaderboard> {
  late final Future<List<Map<String, dynamic>>> _scores;

  @override
  void initState() {
    super.initState();
    _scores = _fetchScores();
  }

  Future<List<Map<String, dynamic>>> _fetchScores() async {
    final response = await Supabase.instance.client
        .from('scores')
        .select()
        .order('score', ascending: false)
        .limit(10);
    return (response as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            widget.game.playState = PlayState.welcome;
          },
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _scores,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final scores = snapshot.data!;
          return ListView.builder(
            itemCount: scores.length,
            itemBuilder: (context, index) {
              final score = scores[index];
              return ListTile(
                title: Text(score['username']?.toString() ?? 'Anonymous'),
                trailing: Text(score['score'].toString()),
              );
            },
          );
        },
      ),
    );
  }
}

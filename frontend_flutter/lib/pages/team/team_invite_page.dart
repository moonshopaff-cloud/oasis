import 'package:flutter/material.dart';

class TeamInvitePage extends StatelessWidget {
  const TeamInvitePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inviter un membre')),
      body: const Center(
        child: Text('TODO: Formulaire d\'invitation (email, rôle)'),
      ),
    );
  }
}

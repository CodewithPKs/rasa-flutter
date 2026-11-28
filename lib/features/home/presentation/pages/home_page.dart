import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';

/// Temporary landing screen after sign-in. Replaced by the spa/dating/events
/// tabs as those features are built.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc b) => b.state.user);
    return Scaffold(
      appBar: AppBar(title: const Text('Rasa')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.celebration,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Welcome${user != null ? ', +${user.phone}' : ''}!',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Spa booking, events aur dating screens coming next.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SecondaryButton(
                key: const Key('home_signOutButton'),
                label: 'Sign out',
                onPressed: () =>
                    context.read<AuthBloc>().add(const AuthSignOutRequested()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

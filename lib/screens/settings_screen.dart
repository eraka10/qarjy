import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/finance_repository.dart';
import '../services/settings_service.dart';

/// Профиль, тақырып (жергілікті сақталады), қосымша туралы және шығу
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.user, required this.repo});

  final User user;
  final FinanceRepository repo;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = SettingsService();
  late final Future<Map<String, dynamic>?> _profile = widget.repo.loadProfile();

  Future<void> _toggleDark(bool value) async {
    SettingsService.themeMode.value = value ? ThemeMode.dark : ThemeMode.light;
    setState(() {});
    await _settings.saveDarkMode(value);
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Шығу'),
        content: const Text('Аккаунттан шыққыңыз келе ме?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Жоқ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Иә, шығу'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    // Алдымен басты бетке ораламыз, содан кейін шығамыз — AuthGate кіру экранын ашады
    Navigator.of(context).popUntil((route) => route.isFirst);
    await AuthService().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SettingsService.themeMode.value == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Баптаулар')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: FutureBuilder<Map<String, dynamic>?>(
              future: _profile,
              builder: (context, snapshot) {
                final name = snapshot.data?['name'] as String? ??
                    widget.user.displayName ??
                    'Пайдаланушы';
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(snapshot.connectionState == ConnectionState.done
                      ? name
                      : 'Жүктелуде...'),
                  subtitle: Text(widget.user.email ?? ''),
                );
              },
            ),
          ),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Қараңғы тақырып'),
              subtitle: const Text('Баптау құрылғыда сақталады'),
              value: isDark,
              onChanged: _toggleDark,
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Qarjy 1.0.0'),
              subtitle: Text(
                  'Жеке қаржыны басқару, шығындарды талдау және бюджетті жоспарлау.\nӘзірлеуші: Сабыр Сабина'),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Аккаунттан шығу'),
          ),
        ],
      ),
    );
  }
}

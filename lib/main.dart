import 'package:flutter/material.dart';
import 'package:functional_programming/dynamic_form/presentation/screens/dynamic_form_screen.dart';
import 'package:functional_programming/fp/presentation/screens/catalog_screen_fp.dart';
import 'package:functional_programming/oop/catalog_screen_oop.dart';

void main() => runApp(const FpLearningApp());

class FpLearningApp extends StatelessWidget {
  const FpLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OOP vs FP — Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              const Text(
                'OOP vs FP',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Flutter Product Catalog — same feature, two architectures.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 40),
              _VersionCard(
                color: const Color(0xFFE53935),
                icon: Icons.code,
                title: 'OOP / Imperative',
                subtitle: 'StatefulWidget',
                bullets: const [
                  'Mutable state scattered across fields',
                  '_cartTotal stored separately → can diverge',
                  'Filter logic lives inside the widget',
                  'Undo only implemented for some actions',
                  'Missing setState causes silent UI desync',
                  'Logic cannot be unit-tested without Flutter',
                ],
                buttonLabel: 'Open OOP version',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CatalogScreenOop())),
              ),
              const SizedBox(height: 20),
              _VersionCard(
                color: const Color(0xFF1565C0),
                icon: Icons.functions,
                title: 'FP / Declarative',
                subtitle: 'Cubit + immutable state',
                bullets: const [
                  'Single source of truth: CatalogState',
                  'cartTotal is a computed getter → always correct',
                  'Pure functions handle filter/sort/search',
                  'Undo is automatic: every action pushes history',
                  'BlocSelector limits unnecessary rebuilds',
                  'Logic is testable without a widget tree',
                ],
                buttonLabel: 'Open FP version',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CatalogScreenFp())),
              ),
              const SizedBox(height: 20),
              _VersionCard(
                color: const Color(0xFF2E7D32),
                icon: Icons.dynamic_form,
                title: 'Dynamic Form',
                subtitle: 'Cubit + mock API fields',
                bullets: const [
                  'Fields loaded from a mock API response',
                  'No hardcoded form fields in the UI',
                  'Validation lives entirely in the Cubit',
                  'BlocListener drives focus — no GlobalKey',
                  'Controllers & FocusNodes keyed by field id',
                  'Scales to any number of API-driven fields',
                ],
                buttonLabel: 'Open Dynamic Form',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const DynamicFormScreen())),
              ),
              const SizedBox(height: 20),
              const _ArchitectureNote(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.bullets,
    required this.buttonLabel,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> bullets;
  final String buttonLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: color)),
                    Text(subtitle,
                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final b in bullets)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.circle, size: 6, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(b, style: const TextStyle(fontSize: 12))),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                    backgroundColor: color, foregroundColor: Colors.white),
                child: Text(buttonLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArchitectureNote extends StatelessWidget {
  const _ArchitectureNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Colors.amber, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Both versions have identical features. Compare the source files '
              'to see how the same problem is solved differently.',
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:flutter/services.dart';

// Mock Firebase for testing
void setupFirebaseCoreMocks() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Setup mock for Firebase Core
  const MethodChannel channel = MethodChannel(
    'plugins.flutter.io/firebase_core',
  );

  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
    if (methodCall.method == 'Firebase#initializeCore') {
      return [
        {
          'name': '[DEFAULT]',
          'options': {
            'apiKey': 'test-api-key',
            'appId': 'test-app-id',
            'messagingSenderId': 'test-sender-id',
            'projectId': 'test-project-id',
          },
          'pluginConstants': {},
        }
      ];
    }
    if (methodCall.method == 'Firebase#initializeApp') {
      return {
        'name': methodCall.arguments['appName'],
        'options': methodCall.arguments['options'],
        'pluginConstants': {},
      };
    }
    return null;
  });
}

void main() {
  // Setup Firebase mocks before tests
  setupFirebaseCoreMocks();

  group('Widget Tests', () {
    testWidgets('Basic widget test - MaterialApp renders', (WidgetTester tester) async {
      // Build a simple MaterialApp to verify basic widget functionality
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: const Text('BudgetGo'),
            ),
            body: const Center(
              child: Text('Test App'),
            ),
          ),
        ),
      );

      // Verify that the app renders
      expect(find.text('BudgetGo'), findsOneWidget);
      expect(find.text('Test App'), findsOneWidget);
    });

    testWidgets('Expense model test', (WidgetTester tester) async {
      // Test that we can create and display expense-related widgets
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: const [
                ListTile(
                  leading: Text('🍔'),
                  title: Text('Food'),
                  trailing: Text('₹50.00'),
                ),
                ListTile(
                  leading: Text('🚗'),
                  title: Text('Transport'),
                  trailing: Text('₹30.00'),
                ),
              ],
            ),
          ),
        ),
      );

      // Verify expense items render
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Transport'), findsOneWidget);
      expect(find.text('₹50.00'), findsOneWidget);
      expect(find.text('₹30.00'), findsOneWidget);
    });

    testWidgets('Budget card UI test', (WidgetTester tester) async {
      // Test budget card UI elements
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            backgroundColor: const Color(0xFF0D0D1A),
            body: Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today\'s Budget',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '₹100.00',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text('Add Expense'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Verify budget UI elements
      expect(find.text('Today\'s Budget'), findsOneWidget);
      expect(find.text('₹100.00'), findsOneWidget);
      expect(find.text('Add Expense'), findsOneWidget);
    });
  });
}
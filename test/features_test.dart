/// KisanForge AI - Feature Tests
/// Widget tests for new feature screens

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kisanforge_ai/features/community/presentation/screens/community_screen.dart';
import 'package:kisanforge_ai/features/settings/presentation/screens/settings_screen.dart';
import 'package:kisanforge_ai/features/weather/presentation/screens/weather_screen.dart';
import 'package:kisanforge_ai/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:kisanforge_ai/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:kisanforge_ai/features/knowledge/presentation/screens/knowledge_screen.dart';
import 'package:kisanforge_ai/features/gamification/presentation/screens/achievements_screen.dart';
import 'package:kisanforge_ai/shared/widgets/app_drawer.dart';

void main() {
  group('Community Screen Tests', () {
    testWidgets('CommunityScreen renders correctly', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CommunityScreen(),
          ),
        ),
      );

      await tester.pump();

      // Verify screen renders
      expect(find.text('Kisan Community'), findsOneWidget);
      expect(find.byIcon(Icons.people_rounded), findsWidgets);
    });

    testWidgets('CommunityScreen shows category filter', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CommunityScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('All'), findsWidgets);
    });
  });

  group('Settings Screen Tests', () {
    testWidgets('SettingsScreen renders correctly', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);
    });

    testWidgets('SettingsScreen has language option', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Language'), findsOneWidget);
    });
  });

  group('Weather Screen Tests', () {
    testWidgets('WeatherScreen renders correctly', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: WeatherScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.byIcon(Icons.water_drop_outlined), findsWidgets);
    });
  });

  group('Calendar Screen Tests', () {
    testWidgets('CalendarScreen renders correctly', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: CalendarScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Crop Calendar'), findsOneWidget);
    });
  });

  group('Inventory Screen Tests', () {
    testWidgets('InventoryScreen renders correctly', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: InventoryScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Farm Inventory'), findsOneWidget);
    });
  });

  group('Knowledge Screen Tests', () {
    testWidgets('KnowledgeScreen renders correctly', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: KnowledgeScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Knowledge Base'), findsOneWidget);
    });
  });

  group('Achievements Screen Tests', () {
    testWidgets('AchievementsScreen renders correctly', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AchievementsScreen(),
          ),
        ),
      );

      await tester.pump();

      expect(find.text('Achievements'), findsOneWidget);
    });
  });

  group('App Drawer Tests', () {
    testWidgets('AppDrawer renders all menu items', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              drawer: AppDrawer(),
              body: SizedBox(),
            ),
          ),
        ),
      );

      // Open drawer
      await tester.dragFrom(
        tester.getTopLeft(find.byType(Scaffold)),
        const Offset(300, 0),
      );
      await tester.pumpAndSettle();

      // Verify main items
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Crop Doctor'), findsOneWidget);
      expect(find.text('Community'), findsOneWidget);
      expect(find.text('Crop Calendar'), findsOneWidget);
      expect(find.text('Weather Hub'), findsOneWidget);
      expect(find.text('Farm Inventory'), findsOneWidget);
      expect(find.text('Knowledge Base'), findsOneWidget);
      expect(find.text('Achievements'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('AppDrawer shows NEW badges', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              drawer: AppDrawer(),
              body: SizedBox(),
            ),
          ),
        ),
      );

      // Open drawer
      await tester.dragFrom(
        tester.getTopLeft(find.byType(Scaffold)),
        const Offset(300, 0),
      );
      await tester.pumpAndSettle();

      // Verify NEW badges exist
      expect(find.text('NEW'), findsWidgets);
    });
  });
}

import 'package:constituency_app/data/models/grievance_model.dart';
import 'package:constituency_app/presentation/widgets/sync_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('shows "Pending Sync" for a pending entry', (tester) async {
    await tester.pumpWidget(
      wrap(const SyncStatusBadge(status: SyncStatus.pending)),
    );

    expect(find.text('Pending Sync'), findsOneWidget);
    expect(find.text('Synced'), findsNothing);
  });

  testWidgets('shows "Synced" for a synced entry', (tester) async {
    await tester.pumpWidget(
      wrap(const SyncStatusBadge(status: SyncStatus.synced)),
    );

    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('Pending Sync'), findsNothing);
  });
}
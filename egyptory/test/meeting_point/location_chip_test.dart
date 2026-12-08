import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/features/meeting_point/widgets/location_sim_sheet.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

void main() {
  test('LocationPresets.near finds a preset only when close', () {
    expect(LocationPresets.near(LocationPresets.alMuizz.position), LocationPresets.alMuizz);
    expect(LocationPresets.near(const LatLng(25.0, 30.0)), isNull);
  });

  testWidgets('the chip shows the simulated place and the sheet teleports', (tester) async {
    final loc = LocationService(simulated: true); // starts at Karnak
    await tester.pumpWidget(ChangeNotifierProvider<LocationService>.value(
      value: loc,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(appBar: AppBar(actions: const [LocationChip()])),
      ),
    ));
    expect(find.text('Simulated · Karnak Temple entrance'), findsOneWidget);

    await tester.tap(find.byType(LocationChip));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Al-Muizz Street'));
    await tester.pumpAndSettle();
    expect(loc.simulatedPosition, LocationPresets.alMuizz.position);
    expect(find.text('Simulated · Al-Muizz Street'), findsOneWidget);
  });
}

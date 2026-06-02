import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_clean_architecture_starter/src/app/root_app_widget.dart';
import 'package:bloc_clean_architecture_starter/src/core/flavors/flavor.dart';
import 'package:bloc_clean_architecture_starter/src/core/flavors/flavor_config.dart';

void main() {
  testWidgets('App renders counter screen', (tester) async {
    FlavorConfig.initialize(Flavor.dev);

    await tester.pumpWidget(const RootAppWidget());
    await tester.pumpAndSettle();

    expect(find.text('Current Count'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });
}
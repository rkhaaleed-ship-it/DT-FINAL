import 'package:ckm_raqib_twin_pro/app/ckm_pro_app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('RAQIB app boots into splash screen', (tester) async {
    await tester.pumpWidget(const CKMRaqibTwinProApp());

    expect(find.text('RAQIB'), findsOneWidget);
    expect(find.text('Digital Twin'), findsOneWidget);
    expect(find.text('HEALTHCARE INTELLIGENCE'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/main.dart';

void main() {
  testWidgets('aplikasi terbuka dan menampilkan dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Hewan Peliharaanku'), findsOneWidget);
    expect(find.text('Lihat Semua Peliharaan'), findsOneWidget);
    expect(find.text('Pengingat Jadwal Pemeriksaan'), findsOneWidget);
  });
}
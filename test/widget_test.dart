import 'package:flutter_test/flutter_test.dart';
import 'package:petcare/data/repositories/fake_repository.dart';
import 'package:petcare/main.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';

void main() {
  testWidgets('aplikasi terbuka dan menampilkan dashboard',
      (WidgetTester tester) async {
    final FakeRepository repo = FakeRepository();
    final PetViewModel viewModel = PetViewModel(
      jenisRepo: repo,
      hewanRepo: repo,
      jadwalRepo: repo,
    );

    await tester.pumpWidget(MyApp(viewModel: viewModel));
    await tester.pumpAndSettle();

    expect(find.text('Hewan Peliharaanku'), findsOneWidget);
    expect(find.text('Lihat Semua Peliharaan'), findsOneWidget);
    expect(find.text('Pengingat Jadwal Pemeriksaan'), findsOneWidget);
  });
}
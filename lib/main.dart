import 'package:flutter/material.dart';
import 'package:petcare/data/repositories/fake_repository.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';
import 'package:petcare/views/screens/dashboard_screens.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final PetViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final FakeRepository repo = FakeRepository();
    _viewModel = PetViewModel(
      jenisRepo: repo,
      hewanRepo: repo,
      jadwalRepo: repo,
    );
    _viewModel.muatData(); // dimuat sekali di sini, bukan di layar
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PetCare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: DashboardScreen(viewModel: _viewModel),
    );
  }
}
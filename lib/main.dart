import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:petcare/data/datasources/database_helper.dart';
import 'package:petcare/data/repositories/sqflite_hewan_repository.dart';
import 'package:petcare/data/repositories/sqflite_jadwal_repository.dart';
import 'package:petcare/data/repositories/sqflite_jenis_repository.dart';
import 'package:petcare/viewmodels/pet_viewmodel.dart';
import 'package:petcare/views/screens/dashboard_screens.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp(viewModel: buatViewModel()));
}

// Satu-satunya tempat yang tahu data disimpan di mana (sqflite).
// Di Android/iOS pakai bawaan. Di desktop sqflite butuh FFI.
PetViewModel buatViewModel() {
  DatabaseFactory? pabrik;
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    pabrik = databaseFactoryFfi;
  }
  final DatabaseHelper helper = DatabaseHelper(factory: pabrik);
  return PetViewModel(
    jenisRepo: SqfliteJenisRepository(helper),
    hewanRepo: SqfliteHewanRepository(helper),
    jadwalRepo: SqfliteJadwalRepository(helper),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.viewModel});

  final PetViewModel viewModel;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.muatData(); // dimuat sekali di sini, bukan di layar
  }

  @override
  void dispose() {
    widget.viewModel.dispose();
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
      home: DashboardScreen(viewModel: widget.viewModel),
    );
  }
}
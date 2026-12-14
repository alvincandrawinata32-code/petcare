import 'package:flutter/material.dart';
import '../../viewmodels/pet_viewmodel.dart';

bool tampilkanPesanAksi(
  ScaffoldMessengerState messenger,
  PetViewModel viewModel,
){
  final String? pesan = viewModel.pesanGalatAksi;
  if (pesan == null) return false;
  messenger.showSnackBar(SnackBar(content:Text(pesan)));
  viewModel.bersihkanPesanAksi();
  return true;
}
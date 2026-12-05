import 'package:flutter/material.dart';

import "../widgets/kartu_statistik.dart";

class DashboardScreen extends StatefulWidget {
    const DashboardScreen({
        super.key,
    });

    @override
    State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
    @override
    Widget build(BuildContext contest){
        return Scaffold(
        appBar: AppBar(
            actions: [],
            title: const Text('Dashboard'),
        ),
        body: ListView(
            addAutomaticKeepAlives: true,
            children: const <Widget>[
                KartuStatistik(judul: 'Total Pets', nilai: '0'),
                KartuStatistik(judul: 'Total belum divaksinasi', nilai: '0'),
            ]
        ),
        );
    }
}


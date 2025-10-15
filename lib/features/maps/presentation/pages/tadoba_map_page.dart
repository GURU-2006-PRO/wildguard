import 'package:flutter/material.dart';
import '../widgets/tadoba_map_view.dart';

class TadobaMapPage extends StatelessWidget {
  const TadobaMapPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: TadobaMapView(),
      ),
    );
  }
}
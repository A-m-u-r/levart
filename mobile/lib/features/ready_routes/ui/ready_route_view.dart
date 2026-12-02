import 'package:first/features/ready_routes/ui/widgets/list_routes.dart';
import 'package:flutter/material.dart';

import 'widgets/header.dart';

class ReadyRoutesView extends StatelessWidget {
  const ReadyRoutesView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Header(),
            ListRoutes(),
          ],
        ),
      ),
    );
  }
}

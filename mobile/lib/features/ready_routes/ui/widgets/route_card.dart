import 'package:auto_route/auto_route.dart';
import 'package:first/app/router/router.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/ready_route_repository.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

class RouteCard extends StatefulWidget {
  final PreviewReadyRoute route;
  const RouteCard({super.key, required this.route});

  @override
  State<RouteCard> createState() => _RouteCardState();
}

class _RouteCardState extends State<RouteCard> {
  bool loading = false;

  Future<void> _save() async {
    setState(() => loading = true);
    try {
      final saved =
          await GetIt.I<ReadyRouteRepository>().createReadyRoute(widget.route);
      if (!mounted) return;
      await context.router.push(DetailRouteRoute(routeId: saved.id));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Не удалось сохранить подборку. Попробуйте ещё раз.'),
      ));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xff0d467b),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(route.cityName, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Text(route.title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Text(route.places.map((place) => place.name).join(' → ')),
        if (route.orderingNote.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(route.orderingNote,
              style: Theme.of(context).textTheme.bodySmall),
        ],
        const SizedBox(height: 12),
        TextButton(
          onPressed: loading ? null : _save,
          child: Text(loading ? 'Сохраняем...' : 'Добавить в мои маршруты'),
        ),
      ]),
    );
  }
}

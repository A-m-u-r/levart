import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:dio/dio.dart';
import 'package:first/app/bloc/bloc.dart';
import 'package:first/features/map_locations/bloc/bloc.dart';
import 'package:first/features/map_locations/ui/widgets/map_bottom_bar.dart';
import 'package:first/shared/widgets/avatar_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:flutter_config_plus/flutter_config_plus.dart';

@RoutePage()
class MapLocationsPage extends StatefulWidget {
  const MapLocationsPage({super.key});

  @override
  State<MapLocationsPage> createState() => _MapLocationsPageState();
}

class _MapLocationsPageState extends State<MapLocationsPage> {
  YandexMapController? _mapController;
  bool loadingPos = false;
  List<MapObject> mapObjects = [];

  @override
  void initState() {
    initMarkers();
    super.initState();
  }

  void initMarkers() async {
    final places = List.of(context.read<MapLocationsBloc>().state.places);
    places.removeWhere(
        (element) => element.latitude == null || element.longitude == null);
    final mapped = await Future.wait(places.map((e) async {
      String? photoLink;
      if (e.mainImage != null) {
        photoLink = '${e.mainImage}';
      }

      return PlacemarkMapObject(
        opacity: 1,
        icon: PlacemarkIcon.single(PlacemarkIconStyle(
            image: BitmapDescriptor.fromBytes(
          await _rawPlacemarkImage(photoLink),
        ))),
        mapId: MapObjectId(e.id.toString()),
        point: Point(latitude: e.latitude!, longitude: e.longitude!),
      );
    }));
    if (!mounted) return;
    setState(() {
      mapObjects = mapped;
    });
    _moveToFirstMarker(15);
  }

  Future<Uint8List> _rawPlacemarkImage(String? imgUrl) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const circleSize = Size(120, 120);
    final circleOffset = Offset(circleSize.height / 2, circleSize.width / 2);
    const radius = 60.0;

    const colorsGradint = [Color(0xFF0D467B), Color(0xFF00FDF1)];
    const gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: colorsGradint,
    );

    final circlePaint = Paint()
      ..shader = gradient
          .createShader(Rect.fromCircle(center: circleOffset, radius: radius));

    final triangle = Path();
    triangle.moveTo(20, 100);
    triangle.lineTo(100, 100);
    triangle.lineTo(60, 150);

    triangle.close();
    canvas.drawPath(
        triangle,
        Paint()
          ..shader = LinearGradient(colors: colorsGradint.reversed.toList())
              .createShader(const Rect.fromLTWH(100, 50, 50, 50)));

    canvas.drawCircle(circleOffset, radius, circlePaint);

    if (imgUrl != null) {
      try {
        final response = await Dio()
            .get(imgUrl, options: Options(responseType: ResponseType.bytes));
        final img = await decodeImageFromList(response.data);
        Path path = Path()
          ..addOval(Rect.fromLTWH(
              12.5, 12.5, circleSize.width * .8, circleSize.height * .8));
        canvas.clipPath(path);
        canvas.drawImage(img, Offset.zero, Paint());
      } catch (_) {
        // Keep the plain marker if the optional image cannot be loaded.
      }
    }

    final image = await recorder
        .endRecording()
        .toImage(circleSize.width.toInt(), circleSize.height.toInt() + 50);
    final pngBytes = await image.toByteData(format: ui.ImageByteFormat.png);

    return pngBytes!.buffer.asUint8List();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mapKey = FlutterConfigPlus.get('YA_MAP_API_KEY');
    if (mapKey == null || mapKey.toString().trim().isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Карта пока не настроена. Список мест доступен в маршруте.'),
        )),
      );
    }
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => MapInfoBloc(),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              YandexMap(
                onMapCreated: _onMapCreated,
                mapObjects: mapObjects,
              ),
              MapBottomBar(onCenter: _centerMyPos),
              const Positioned(
                top: 20,
                right: 20,
                child: AvatarButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _onMapCreated(YandexMapController controller) async {
    _mapController = controller;
    _moveToFirstMarker(15);
  }

  _centerMyPos() async {
    _moveToFirstMarker(17);
  }

  void _moveToFirstMarker(double zoom) {
    final controller = _mapController;
    if (controller == null || mapObjects.isEmpty) return;
    final point = (mapObjects.first as PlacemarkMapObject).point;
    controller.moveCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: point, zoom: zoom)));
  }
}

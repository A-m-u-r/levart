import 'package:cached_network_image/cached_network_image.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/models/city/city.dart';
import 'package:flutter/material.dart';

class CityCard extends StatefulWidget {
  final City city;
  final double rating;
  final bool active;

  const CityCard({
    super.key,
    required this.rating,
    required this.city,
    required this.active,
  });

  @override
  State<CityCard> createState() => _CityCardState();
}

class _CityCardState extends State<CityCard> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 300),
        lowerBound: 0,
        upperBound: 1);
    _animation =
        CurvedAnimation(parent: _animationController, curve: Curves.linear);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.active) {
      //_animationController.forward();
    } else {
      // _animationController.reverse();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      margin: const EdgeInsets.symmetric(
        vertical: 20,
        //vertical: widget.active ? 10 : 30,
        horizontal: 18,
      ),
      padding: const EdgeInsets.fromLTRB(22, 21, 20, 22),
      decoration: BoxDecoration(
          //todo fix shadod
          /* boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(13, 70, 123, .25),
              offset: Offset(5, 14),
              blurRadius: 25,
              spreadRadius: 0,
              blurStyle: BlurStyle.solid,
            ),
          ],*/
          borderRadius: BorderRadius.circular(32),
          image: DecorationImage(
              image: CachedNetworkImageProvider(
                  '$baseUrl/${widget.city.backgroundPath}'),
              fit: BoxFit.fill),
          color: Colors.white),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox.shrink(),
          Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(
              widget.city.name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
            ScaleTransition(
              scale: _animation,
              child: Text(
                widget.city.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            )
          ])
        ],
      ),
    );
  }
}

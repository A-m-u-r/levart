import 'package:first/features/place_info/bloc/bloc.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Photos extends StatefulWidget {

  const Photos({super.key});

  @override
  State<Photos> createState() => _PhotosState();
}

class _PhotosState extends State<Photos> {
  final PageController _pageController = PageController(viewportFraction: .9);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaceBloc, PlaceState>(builder: (context, state){
      if(state.status == RequestStatus.success){
        final images = state.placeFull?.images;
        if(images == null){
          return Container(
            height: 340,
            alignment: Alignment.center,
          );
        }


        return SizedBox(
          height: 340,
          child: PageView.builder(
              controller: _pageController,
              itemCount: images.length,
              itemBuilder: (context, index) {
                final photo = images[index];

                return Container(
                  margin: const EdgeInsets.all(8),
                  width: MediaQuery.of(context).size.width - 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    image: DecorationImage(
                      fit: BoxFit.cover,
                      image: NetworkImage(photo),
                    ),
                  ),
                );
              }),
        );


      }
      return const Text('');
    });
  }
}
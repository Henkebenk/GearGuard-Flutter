import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gearguard/model.dart';
import '../viewmodel.dart';
import '../widgets/app_banner_large.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late BikeListViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = BikeListViewModel(BikeList());
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                AppBannerLarge(),
                Carousel(bikeList: _viewModel),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BikeCard extends StatelessWidget {
  final Bike bike;

  const BikeCard({required this.bike, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      child: Card(
        elevation: 2,
        color: const Color(0xFF4b4b4b),
        margin: EdgeInsets.all(0),
        child: Column(
          children: <Widget>[
            Container(
              margin: const EdgeInsets.fromLTRB(0, 16, 0, 0),
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  SizedBox(
                    width: 8,
                  ),
                  maintananceIconButton('chain'),
                  maintananceIconButton('fork'),
                  maintananceIconButton('derailleur'),
                  maintananceIconButton('pedals'),
                  maintananceIconButton('tire'),
                  maintananceIconButton('brake-pad'),
                  maintananceIconButton('brake-lever'),
                  SizedBox(
                    width: 8,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/${bike.image}.png',
                    height: 252,
                    width: double.infinity,
                  ),
                  Text(
                    "${bike.brand} ${bike.model}",
                    style: const TextStyle(fontSize: 40.0, color: Colors.white),
                  ),
                  Text(
                    "${bike.mileage}km",
                    style: const TextStyle(
                        fontSize: 20.0, color: Color(0xFFbbbbbb)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Container maintananceIconButton(iconName) {
    return Container(
      width: 64,
      margin: const EdgeInsets.fromLTRB(8, 0, 8, 0),
      child: IconButton.filled(
        onPressed: null,
        icon: SvgPicture.asset(
          'assets/icons/$iconName.svg',
          width: 32,
          height: 32,
          colorFilter: const ColorFilter.mode(
            Color(0xFFbbbbbb),
            BlendMode.srcIn,
          ),
        ),
        iconSize: 42,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF323232),
          padding: const EdgeInsets.all(8),
          disabledBackgroundColor: const Color(0xFF323232),
        ),
      ),
    );
  }
}

class Carousel extends StatefulWidget {
  final BikeListViewModel bikeList;

  const Carousel({required this.bikeList, Key? key}) : super(key: key);

  @override
  State<Carousel> createState() => _CarouselState();
}

class _CarouselState extends State<Carousel> {
  int position = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 570,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 490,
            child: PageView.builder(
              onPageChanged: (pageposition) {
                setState(() {
                  position = pageposition;
                });
              },
              itemCount: widget.bikeList.getBikeCount(),
              itemBuilder: (context, pagePosition) {
                return BikeCard(
                    bike: widget.bikeList.getBikes().bikes[pagePosition]);
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              indicatorCircle(0),
              const SizedBox(
                width: 8,
              ),
              indicatorCircle(1),
            ],
          )
        ],
      ),
    );
  }

  Widget indicatorCircle(int p) {
    return Container(
      height: 12,
      width: 12,
      decoration: BoxDecoration(
          color: position == p ? Color(0xFFbbbbbb) : Color(0xFF4b4b4b),
          borderRadius: const BorderRadius.all(Radius.circular(24))),
    );
  }
}

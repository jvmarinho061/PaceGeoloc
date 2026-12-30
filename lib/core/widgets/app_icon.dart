import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AppIcons {
  paceSymbol('pace_symbol', Size(22, 20)),
  play('play', Size(13, 14)),
  paceGauge('pace_gauge', Size.square(16), Offset(2.1, 3.43)),
  stopwatch('stopwatch', Size.square(16), Offset(2.43, 1.3)),
  target('target', Size.square(19), Offset(2.34, 2.34)),
  route('route', Size.square(20), Offset(1.79, 3.46)),
  chevronRight('chevron_right', Size.square(15), Offset(5.72, 3.22)),
  home('nav_home', Size.square(19), Offset(2.26, 2.1)),
  activity('nav_activity', Size.square(19), Offset(2.49, 2.89)),
  profile('nav_profile', Size.square(19), Offset(3.29, 3.13)),
  chevronRightLarge('chevron_right_large', Size.square(20)),
  mail('mail', Size.square(20)),
  lock('lock', Size.square(20)),
  logout('logout', Size.square(20)),
  eye('eye', Size.square(20)),
  google('google', Size.square(18)),
  calendar('calendar', Size.square(19)),
  bolt('bolt', Size.square(19)),
  add('add', Size.square(17)),
  close('close', Size.square(20)),
  forward('forward', Size.square(18));

  const AppIcons(this._name, this.size, [this.offset = Offset.zero]);

  final String _name;
  final Size size;
  final Offset offset;

  String get asset => 'assets/icons/$_name.svg';
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.color});

  final AppIcons icon;

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color;

    return SizedBox.fromSize(
      size: icon.size,
      child: Stack(
        children: [
          Positioned(
            left: icon.offset.dx,
            top: icon.offset.dy,
            child: SvgPicture.asset(
              icon.asset,
              excludeFromSemantics: true,
              colorFilter: color == null
                  ? null
                  : ColorFilter.mode(color, BlendMode.srcIn),
            ),
          ),
        ],
      ),
    );
  }
}

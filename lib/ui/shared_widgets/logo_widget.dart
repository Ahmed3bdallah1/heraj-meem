import 'package:flutter/material.dart';
import '../../gen/assets.gen.dart';
import '../../helper/responsive.dart';

class LogoWidget extends StatelessWidget {
  const LogoWidget({
    this.colorText,
    this.colorImage,
    super.key,
  });

  final Color? colorText;
  final Color? colorImage;

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    return Image.asset(
      Assets.base.logoSplash.path,
      height: 150,
    );
  }
}

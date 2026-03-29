import 'package:flutter/material.dart';

enum FormFactor { phone, tablet }

FormFactor formFactor(BuildContext context) {
  return MediaQuery.sizeOf(context).shortestSide >= 600
      ? FormFactor.tablet
      : FormFactor.phone;
}

EdgeInsets pagePadding(BuildContext context) {
  final isTablet = formFactor(context) == FormFactor.tablet;
  return EdgeInsets.symmetric(horizontal: isTablet ? 24 : 14, vertical: 12);
}


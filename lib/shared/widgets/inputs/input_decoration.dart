import 'package:flutter/material.dart';
import '../../../core/theme/app_dimensions.dart';

InputBorder inputBorder(Color color) {
  return OutlineInputBorder(
    borderRadius: AppDimensions.radiusMd,
    borderSide: BorderSide(color: color),
  );
}

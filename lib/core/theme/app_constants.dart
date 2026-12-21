import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

abstract final class AppConstants{
  static const borderRadius= BorderRadius.all(Radius.circular(12));
  static const subtitleStyle= TextStyle( fontSize: 12,fontWeight: FontWeight.w300);
  static const titleStyle= TextStyle( fontSize: 16,fontWeight: FontWeight.w600);
  static const defaultPadding= EdgeInsets.symmetric(horizontal: 8,vertical: 4);
  static const extraPadding= EdgeInsets.symmetric(horizontal: 16,vertical: 8);
  static const defaultIconSize= 20.0;
  static const defaultSpacing=8.0;
  static final defaultDateFormat=DateFormat("d MMM y, EEE");

}
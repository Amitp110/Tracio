@Deprecated('Do not use this file directly. Use core.dart instead.')
library;
import 'package:flutter/material.dart';
extension NavigationExtension on BuildContext {
  ///
  void pop(){
    Navigator.of(this).pop();
  }

  ///
  void push({required String routeName, Object? arguments}){
    Navigator.of(this).pushNamed(routeName, arguments: arguments);
  }

  ///
  void pushReplacement({required String routeName, Object? arguments}){
    Navigator.of(this).pushReplacementNamed(routeName, arguments: arguments);
  }

  ///
  void pushAndRemoveUntil({required String routeName, Object? arguments}){
    Navigator.of(this).pushNamedAndRemoveUntil(routeName, (route) => false, arguments: arguments);
  }
}
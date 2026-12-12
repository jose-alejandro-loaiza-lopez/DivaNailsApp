import 'package:flutter/material.dart';

class ClientRowControllers {
  final TextEditingController phone = TextEditingController();
  final TextEditingController name = TextEditingController();
  final TextEditingController lastName = TextEditingController();
  final TextEditingController location = TextEditingController();
  final FocusNode phoneFocus = FocusNode();
  final FocusNode nameFocus = FocusNode();
  final FocusNode lastNameFocus = FocusNode();
  final FocusNode locationFocus = FocusNode();
  int? birthDay;
  int? birthMonth;

  void dispose() {
    phone.dispose();
    name.dispose();
    lastName.dispose();
    location.dispose();
    phoneFocus.dispose();
    nameFocus.dispose();
    lastNameFocus.dispose();
    locationFocus.dispose();
  }
}

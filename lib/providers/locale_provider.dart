import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// كلاس بيتحكم في اللغة
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    return const Locale('ar', ''); // اللغة الافتراضية
  }

  // دالة لتغيير اللغة
  void setLocale(Locale locale) {
    state = locale;
  }
}

// الـ Provider اللي هنستخدمه في التطبيق
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(() {
  return LocaleNotifier();
});
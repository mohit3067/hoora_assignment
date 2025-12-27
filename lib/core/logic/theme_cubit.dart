import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  void toggleTheme() {
    // Determine whether the app is currently showing dark mode.
    final platformBrightness =
        SchedulerBinding.instance.platformDispatcher.platformBrightness;

    final isCurrentlyDark = state == ThemeMode.dark ||
        (state == ThemeMode.system && platformBrightness == Brightness.dark);

    emit(isCurrentlyDark ? ThemeMode.light : ThemeMode.dark);
  }
}

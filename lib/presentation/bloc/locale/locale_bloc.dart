import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'locale_event.dart';
import 'locale_state.dart';

class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  static const _keyLocale = 'bot_locale';

  final SharedPreferences _prefs;

  LocaleBloc(this._prefs) : super(const LocaleState()) {
    on<LocaleLoaded>(_onLoaded);
    on<LocaleChanged>(_onChanged);
    add(const LocaleLoaded());
  }

  void _onLoaded(LocaleLoaded event, Emitter<LocaleState> emit) {
    final lang = _prefs.getString(_keyLocale) ?? 'en';
    emit(LocaleState(locale: Locale(lang)));
  }

  Future<void> _onChanged(
    LocaleChanged event,
    Emitter<LocaleState> emit,
  ) async {
    emit(LocaleState(locale: event.locale));
    await _prefs.setString(_keyLocale, event.locale.languageCode);
  }
}

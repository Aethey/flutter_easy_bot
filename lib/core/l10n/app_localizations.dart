import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const delegate = _AppLocalizationsDelegate();

  static const supportedLocales = [Locale('en'), Locale('ja'), Locale('zh')];

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'howCanIHelp': 'How can I help you today?',
      'messageHint': 'Message BOT...',
      'newChat': 'New chat',
      'history': 'History',
      'newConversation': 'New conversation',
      'noConversations': 'No conversations yet',
      'settings': 'Settings',
      'appearance': 'Appearance',
      'themeMode': 'Theme mode',
      'colorTheme': 'Color theme',
      'language': 'Language',
      'system': 'System',
      'light': 'Light',
      'dark': 'Dark',
      'midnight': 'Midnight',
      'ocean': 'Ocean',
      'violet': 'Violet',
      'sage': 'Sage',
      'sunset': 'Sunset',
      'rose': 'Rose',
      'english': 'English',
      'japanese': '日本語',
      'chinese': '中文',
    },
    'ja': {
      'howCanIHelp': '今日は何をお手伝いできますか？',
      'messageHint': 'BOTにメッセージを送信...',
      'newChat': '新しいチャット',
      'history': '履歴',
      'newConversation': '新しい会話',
      'noConversations': 'まだ会話がありません',
      'settings': '設定',
      'appearance': '外観',
      'themeMode': 'テーマモード',
      'colorTheme': 'カラーテーマ',
      'language': '言語',
      'system': 'システム',
      'light': 'ライト',
      'dark': 'ダーク',
      'midnight': 'ミッドナイト',
      'ocean': 'オーシャン',
      'violet': 'バイオレット',
      'sage': 'セージ',
      'sunset': 'サンセット',
      'rose': 'ローズ',
      'english': 'English',
      'japanese': '日本語',
      'chinese': '中文',
    },
    'zh': {
      'howCanIHelp': '今天有什么需要帮忙的吗？',
      'messageHint': '发送消息给 BOT...',
      'newChat': '新对话',
      'history': '历史记录',
      'newConversation': '新对话',
      'noConversations': '暂无对话',
      'settings': '设置',
      'appearance': '外观',
      'themeMode': '主题模式',
      'colorTheme': '颜色主题',
      'language': '语言',
      'system': '跟随系统',
      'light': '浅色',
      'dark': '深色',
      'midnight': '深夜',
      'ocean': '海洋',
      'violet': '紫罗兰',
      'sage': '鼠尾草',
      'sunset': '日落',
      'rose': '玫瑰',
      'english': 'English',
      'japanese': '日本語',
      'chinese': '中文',
    },
  };

  String _get(String key) {
    final lang = locale.languageCode;
    return _strings[lang]?[key] ?? _strings['en']![key] ?? key;
  }

  String get howCanIHelp => _get('howCanIHelp');
  String get messageHint => _get('messageHint');
  String get newChat => _get('newChat');
  String get history => _get('history');
  String get newConversation => _get('newConversation');
  String get noConversations => _get('noConversations');
  String get settings => _get('settings');
  String get appearance => _get('appearance');
  String get themeMode => _get('themeMode');
  String get colorTheme => _get('colorTheme');
  String get language => _get('language');
  String get system => _get('system');
  String get light => _get('light');
  String get dark => _get('dark');
  String get midnight => _get('midnight');
  String get ocean => _get('ocean');
  String get violet => _get('violet');
  String get sage => _get('sage');
  String get sunset => _get('sunset');
  String get rose => _get('rose');
  String get english => _get('english');
  String get japanese => _get('japanese');
  String get chinese => _get('chinese');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

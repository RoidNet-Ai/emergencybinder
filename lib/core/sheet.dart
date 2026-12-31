import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';

/// The emergency sheet: five answers, and nothing else required.
///
/// The sheet is the product. Everything the app offers beyond it is optional
/// depth, so this model stays small on purpose: a map of answers and the time it
/// was last changed. A field that is empty is simply absent, and a card built on
/// absent fields is never shown, because an empty section reads as homework.
class Sheet {
  Sheet({Map<String, String>? answers, this.updatedAt})
      : answers = answers ?? <String, String>{};

  static const String storageKey = 'sheet_v1';

  /// The five questions, in the order they are asked.
  static const List<String> questions = <String>[
    'household',
    'call1',
    'call2',
    'meds',
    'papers',
    'copy',
  ];

  final Map<String, String> answers;
  final DateTime? updatedAt;

  String? operator [](String key) {
    final value = answers[key];
    return (value == null || value.trim().isEmpty) ? null : value.trim();
  }

  bool get isEmpty => answers.values.every((v) => v.trim().isEmpty);

  /// A sheet is worth showing once it can answer the first question someone
  /// else would ask: who lives here, and who to call.
  bool get isReady => this['household'] != null || this['call1'] != null;

  /// The two answers that name someone to call. They hold a name or a
  /// relationship, and a phone number typed into one is dropped: the sheet says
  /// who to call, and a number printed on it is the one piece of personal data
  /// this app must not carry as text. A number kept as text also reads in the
  /// wrong order on a right-to-left line, which is how one reached a store
  /// frame with its groups swapped.
  static const List<String> contactQuestions = <String>['call1', 'call2'];

  /// A phone number in either keyboard's digits, with the spaces, dashes and
  /// brackets people type between the groups.
  static final RegExp _phoneRun =
      RegExp(r'[+]?[0-9][0-9\s\-().]{3,}[0-9]|[+]?[0-9]{4,}');

  /// The answer with any phone number taken out, and the punctuation it left
  /// behind tidied so the answer still reads as a sentence.
  static String withoutNumber(String value) {
    var out = value.replaceAll(_phoneRun, ' ');
    out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
    out = out.replaceAll(RegExp(r'[\u060C,;:/\-]+\s*$'), '').trim();
    return out;
  }

  Sheet withAnswer(String key, String? value) {
    final next = Map<String, String>.from(answers);
    if (value == null || value.trim().isEmpty) {
      next.remove(key);
    } else {
      // Every number is Latin, whatever keyboard typed it. An Arabic keyboard
      // writes Arabic-Indic digits, and a sheet someone dials from cannot hold a number in a
      // form that reads differently depending on which way the line runs.
      var stored = latinDigits(value).trim();
      if (contactQuestions.contains(key)) stored = withoutNumber(stored);
      if (stored.isEmpty) {
        next.remove(key);
      } else {
        next[key] = stored;
      }
    }
    return Sheet(answers: next, updatedAt: DateTime.now());
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'answers': answers,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  static Sheet fromJson(Map<String, dynamic> json) {
    final raw = json['answers'];
    final map = <String, String>{};
    if (raw is Map) {
      raw.forEach((k, v) {
        if (v is String) map['$k'] = v;
      });
    }
    final at = json['updatedAt'];
    return Sheet(
      answers: map,
      updatedAt: at is String ? DateTime.tryParse(at) : null,
    );
  }

  static Future<Sheet?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return fromJson(decoded);
    } on FormatException {
      return null;
    }
    return null;
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(toJson()));
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}

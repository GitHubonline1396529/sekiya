import 'dart:convert';

import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sekiya/data/preferences.dart';
import 'package:sekiya/ui/browse.dart';
import 'package:sekiya/ui/shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support.dart';

void main() {
  Future<Preferences> prefs({int font = 0}) async {
    SharedPreferences.setMockInitialValues({
      'preferences': jsonEncode({'font': font}),
    });
    return Preferences(await SharedPreferences.getInstance(), tv: false);
  }

  test('界面字体只在自己选项下提供中文字体回退', () async {
    final settings = await prefs();
    expect(settings.font, isNull);
    expect(settings.fontFallback, isNull);
    settings.select(Choice.font, 1);
    expect(settings.font, 'serif');
    expect(settings.fontFallback, same(Preferences.serifFallbacks));
    expect(settings.fontFallback, contains('Noto Serif CJK SC'));
    expect(settings.fontFallback, contains('SimSun'));
    settings.select(Choice.font, 2);
    expect(settings.font, 'monospace');
    expect(settings.fontFallback, same(Preferences.monospaceFallbacks));
    expect(settings.fontFallback, contains('Noto Sans Mono CJK SC'));
    expect(settings.fontFallback, isNot(contains('Noto Serif CJK SC')));
  });

  testWidgets('衬线主题在界面和播放器选项面板中携带中文回退', (tester) async {
    await mountApp(tester, values: {'preferences': '{"font":1}'});
    final theme = Theme.of(tester.element(find.byType(Shell)));
    expect(theme.textTheme.bodyMedium?.fontFamily, 'serif');
    expect(theme.textTheme.bodyMedium?.fontFamilyFallback, Preferences.serifFallbacks);

    await tester.tap(find.text('片段 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('播放选项'));
    await tester.pumpAndSettle();
    final sheet = tester.element(find.byKey(const ValueKey('player-bottom-sheet')));
    final sheetTheme = Theme.of(sheet);
    expect(sheetTheme.textTheme.bodyMedium?.fontFamily, 'serif');
    expect(sheetTheme.textTheme.bodyMedium?.fontFamilyFallback, Preferences.serifFallbacks);
  });

  testWidgets('代码块使用等宽字体的中文回退', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: BodyText('`code`'))));
    final markdown = tester.widget<MarkdownBody>(find.byType(MarkdownBody));
    expect(markdown.styleSheet?.code?.fontFamily, 'monospace');
    expect(markdown.styleSheet?.code?.fontFamilyFallback, Preferences.monospaceFallbacks);
  });
}

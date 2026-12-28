import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_utils.dart';

void main() {
  testWidgets('media query in a style tag does not crash', (tester) async {
    await tester.pumpWidget(
      TestApp(
        child: Html(
          data: '<style>@media (max-width: 600px) { p { color: red; } }</style>'
              '<p>Text</p>',
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Text', findRichText: true), findsOneWidget);
  });

  testWidgets('rules around a media query still apply', (tester) async {
    await tester.pumpWidget(
      TestApp(
        child: Html(
          data: '<style>'
              'p { color: #00ff00; }'
              '@media (max-width: 600px) { p { color: #ff0000; } }'
              'p { font-size: 30px; }'
              '</style>'
              '<p>Text</p>',
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    TextStyle? style;
    final text =
        tester.widget<RichText>(find.text('Text', findRichText: true).first);
    void walk(InlineSpan span, TextStyle inherited) {
      if (span is! TextSpan) return;
      final merged = inherited.merge(span.style);
      if (span.text == 'Text') style = merged;
      span.children?.forEach((child) => walk(child, merged));
    }

    walk(text.text, const TextStyle());
    expect(style?.color, const Color(0xff00ff00));
    expect(style?.fontSize, 30);
  });
}

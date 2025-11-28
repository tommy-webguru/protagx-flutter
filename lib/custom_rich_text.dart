import 'package:flutter/material.dart';

/// https://damaschin-alexandra.medium.com/convert-text-into-textspans-in-flutter-using-regex-96a60dd5f17f

class TextWithTag {
  TextWithTag({
    this.text,
    this.style,
  });

  final String? text;

  TextStyle? style;
}

class RichTextData {
  RichTextData({
    required this.textWithTags,
  });

  final List<TextWithTag> textWithTags;
}

class CustomRichText extends StatelessWidget {
  const CustomRichText({
    super.key,
    required this.richTextData
  });

  final RichTextData richTextData;

  @override
  Widget build(BuildContext context) {
    final defaultTextStyle =
    const TextStyle(
      color: Color(0xFF191919),
      fontSize: 16,
      fontFamily: 'Berlin Type',
      fontWeight: FontWeight.w400,
    );

    final widgets = <InlineSpan>[];

    for (final rt in richTextData.textWithTags) {
      widgets.add(
        TextSpan(
          text: rt.text,
          style: rt.style ?? defaultTextStyle,
        ),
      );
    }

    return RichText(
      text: TextSpan(
        children: widgets,
      ),
    );
  }

  static RichTextData textTransformation({
    required BuildContext context,
    required String text,
    Color? boldAndItalicTextColor,
    Color? boldTextColor,
    Color? italicTextColor,
    Color? underlineTextColor,
  }) {
    final regex = RegExp(r'((?:<([A-Za-z])>)+)(.*?)(?:<\/[A-Za-z]>)+');

    final matches = regex.allMatches(text);

    final richText = RichTextData(textWithTags: []);

    var currentIndex = 0;

    for (final match in matches) {
      final beforeText = text.substring(currentIndex, match.start);

      const defaultTextColor = Color(0xFF191919);

      if (beforeText.isNotEmpty) {
        richText.textWithTags.add(
          TextWithTag(
            text: beforeText,
          ),
        );
      }

      final tags = match.group(1);

      if (tags != null) {
        var newTextStyle = TextStyle(
          fontSize: 16,
          fontFamily: 'Berlin Type',
          fontWeight: FontWeight.w400,
        ).copyWith(
          color: defaultTextColor,
        );

        if (tags.contains('b')) {
          newTextStyle = newTextStyle.copyWith(
            fontWeight: FontWeight.w700,
            color: boldAndItalicTextColor,
          );
        }

        if (tags.contains('i')) {
          newTextStyle = newTextStyle.copyWith(
            fontStyle: FontStyle.italic,
            color: boldAndItalicTextColor,
          );
        }

        if (tags.contains('u')) {
          newTextStyle = newTextStyle.copyWith(
            decoration: TextDecoration.underline,
            color: Color(0xFF324FA3),
          );
        }

        richText.textWithTags.add(
          TextWithTag(
            text: match.group(3).toString(),
            style: newTextStyle,
          ),
        );
      }

      currentIndex = match.end;
    }

    final remainingText = text.substring(currentIndex);

    if (remainingText.isNotEmpty) {
      richText.textWithTags.add(
        TextWithTag(
          text: remainingText,
        ),
      );
    }

    return richText;
  }
}
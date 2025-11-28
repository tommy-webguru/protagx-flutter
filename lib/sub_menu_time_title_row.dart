import 'package:flutter/material.dart';

class SubMenuTimeTitleRow extends StatelessWidget {
  final bool isMobile;

  const SubMenuTimeTitleRow({super.key, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return isMobile
            ? Column(
          spacing: 10.0,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Zeitfenster:",
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Color(0xFF191919),
                fontSize: 16,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
              ),
            ),
            Align(alignment: Alignment.topRight, child: Row(
              spacing: 10.0,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _customTitle('08:00 - 12:00'),
                _customTitle('15:00 - 19:00'),
                _customTitle('08:00 - 19:00')
              ],
            ),)
          ],
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 20.0,
          children: [
            // Left side with two Text widgets spaced
            Text(
              "Zeitfenster:",
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Color(0xFF191919),
                fontSize: 16,
                fontFamily: 'Berlin Type',
                fontWeight: FontWeight.w700,
              ),
            ),
            Expanded(child: Row(
              spacing: 10.0,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _customTitle('08:00 - 12:00'),
                _customTitle('15:00 - 19:00'),
                _customTitle('08:00 - 19:00')
              ],
            ),)
          ],
        );
      },
    );
  }

  Widget _customTitle(String label) {
    return Flexible(
      fit: FlexFit.loose,
      child: ElevatedButton(
        style: _buttonStyle(),
        onPressed: null,
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            color: Color(0xFF191919),
            fontSize: 16,
            fontFamily: 'Berlin Type',
            fontWeight: FontWeight.w400,
            decorationColor: Color(0xFF13245B),
            decorationThickness: 2.0,
          ),
        ),
      )
    );
  }

  ButtonStyle _buttonStyle() {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Color(0xFFFFFFFF),
      foregroundColor: Color(0xFFFFFFFF),
      disabledBackgroundColor: Color(0xFFFFFFFF),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 5.0 : 20.0),
      fixedSize: Size.fromHeight(32.0),
      minimumSize: Size(isMobile ? 80 : 120, 32),
      alignment: Alignment.center, // Ensure text is centered
    );

    return buttonStyle;
  }
}

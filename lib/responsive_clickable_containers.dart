import 'package:flutter/cupertino.dart';

class ResponsiveClickableContainers extends StatelessWidget {
  final bool isMobile;
  final List<Widget> widgets;

  const ResponsiveClickableContainers({
    super.key,
    required this.isMobile,
    required this.widgets,
  });

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Column(
        children: widgets
            .map(
              (widget) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: widget,
              ),
            )
            .toList(),
      );
    } else {
      return LayoutBuilder(
        builder: (context, constraints) {
          double totalSpacing = 10 * (widgets.length - 1);
          double containerWidth =
              (constraints.maxWidth - totalSpacing) / widgets.length;

          return IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch, // ⬅️ Required
                children: List.generate(widgets.length, (index) {
                  return Container(
                    width: containerWidth,
                    margin: EdgeInsets.only(
                      right: index < widgets.length - 1 ? 10 : 0,
                    ),
                    child: widgets[index],
                  );
                }),
              ),
            ),
          );
        },
      );
    }
  }
}

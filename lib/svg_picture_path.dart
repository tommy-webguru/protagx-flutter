import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'order.dart';
import 'package.dart';
import 'product.dart';
import 'selection_provider.dart';
import 'striped_path_painter.dart';
import 'svg_path_data.dart';

class SvgPicturePath extends StatelessWidget {
  final Widget widget;
  final Path path;
  final Color color;
  final String id;

  const SvgPicturePath({
    super.key,
    required this.id,
    required this.widget,
    required this.path,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final Rect pathBounds = path.getBounds();
    final Offset centerOfPathBounds = pathBounds.center;
    const double iconSize = 24.0 / 4.0;

    Order order = context.watch<Order>();
    Product product = order.getProduct(id);
    Package package = order.package;
    bool visible = product.sku > 0 && (product.packages.isEmpty || product.packages.contains(package));
    String iconName = product.icon;
    IconData iconData = getIconFromString(iconName);

    return visible ? Stack( // Stack, um das Icon überlagern zu können
      clipBehavior: Clip.none, // Erlaubt dem Icon, außerhalb der Grenzen des Stacks zu ragen, falls nötig
      children: [
        Consumer<SelectionProvider>(
          builder: (context, selection, consumerChild) {
            return Visibility(
              visible: selection.isSelected(id),
              replacement: CustomPaint(
                painter: StripedPathPainter(path: path, color: color),
                // Es ist wichtig, dass CustomPaint (oder sein Parent) eine Größe hat,
                // die den Pfad umschließt, damit der Stack korrekt dimensioniert wird.
                // Oft wird dies durch das Parent-Widget oder explizite Größenangaben erreicht.
                // Wenn der Pfad z.B. bei (0,0) beginnt, ist das oft kein Problem.
              ),
              child: widget,
            );
          },
        ),
        // Positioniertes Icon
        // Nur anzeigen, wenn iconData vorhanden ist
        if (iconData != null)
          Positioned(
            // Positioniere die linke obere Ecke des Icons so,
            // dass das Icon selbst im Mittelpunkt des Pfades zentriert ist.
            left: centerOfPathBounds.dx - (iconSize / 2),
            top: centerOfPathBounds.dy - (iconSize / 2),
            child: Icon(
              iconData,
              color: Colors.white, // Beispiel-Icon-Farbe
              size: iconSize, // Beispiel-Icon-Größe
            ),
          ),
      ],
    ) : SizedBox.shrink();
  }

  SvgPathData getSvgPathData() {
    return SvgPathData(path, id ?? "null");
  }

  IconData getIconFromString(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'deck':
        return Icons.deck;
      case 'store':
        return Icons.store;
      case 'festival':
        return Icons.festival;
      case 'storefront':
        return Icons.storefront;
      case 'skillet':
        return Icons.flatware;
      case 'flatware':
        return Icons.flatware;
      case 'theater_comedy':
        return Icons.theater_comedy;
      case 'warehouse':
        return Icons.warehouse;
      default:
        return Icons.shelves;
    }
  }
}

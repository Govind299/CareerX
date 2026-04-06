import 'package:flutter/material.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final List<Color>? headerGradient;
  final double? headerHeight;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.headerGradient,
    this.headerHeight = 8,
  });

  @override
  Widget build(BuildContext context) {
    Widget cardContent =
        padding != null ? Padding(padding: padding!, child: child) : child;

    if (headerGradient != null) {
      cardContent = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: headerHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: headerGradient!),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
          ),
          cardContent,
        ],
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: cardContent,
    );
  }
}

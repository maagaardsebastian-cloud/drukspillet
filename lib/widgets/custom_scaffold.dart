import 'package:flutter/material.dart';

/// Genbrugelig scaffold med centralt logo i AppBar.
/// Holder toolbar-højden normal, men viser et større logo.
class CustomScaffold extends StatelessWidget {
  final Widget body;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Widget? floatingActionButton;

  /// Hvis du vil vise tekst i stedet for logo nogle steder, sæt [titleText].
  final String? titleText;

  /// Justér hvis du vil gøre logoet lidt større/mindre (uden at ændre barens højde).
  static const double _logoHeight = 70; // passer i AppBars standardhøjde (56)

  const CustomScaffold({
    super.key,
    required this.body,
    this.actions,
    this.bottom,
    this.floatingActionButton,
    this.titleText,
  });

  @override
  Widget build(BuildContext context) {
    final titleWidget = (titleText == null)
        ? Image.asset(
            'assets/images/logo.png',
            height: _logoHeight, // stort logo, men baren forbliver normal
          )
        : Text(
            titleText!,
            style: Theme.of(context).appBarTheme.titleTextStyle,
          );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        // bevar normal højde så baren ikke bliver større
        toolbarHeight: kToolbarHeight,
        centerTitle: true,
        title: titleWidget,
        actions: actions,
        bottom: bottom,
      ),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}

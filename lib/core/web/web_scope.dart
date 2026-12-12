import 'package:flutter/widgets.dart';

import '../theme/app_tokens.dart';

/// Whether the app runs in a web browser (the Relaxxify website) or as the
/// phone app, and whether the browser window is wide. `App` places one above
/// every screen; a test puts one above a page to see the website's version
/// of it.
class WebScope extends StatelessWidget {
  const WebScope({super.key, required this.inBrowser, required this.child});

  final bool inBrowser;
  final Widget child;

  @override
  Widget build(BuildContext context) => _WebScopeData(
    inBrowser: inBrowser,
    // The window's own width: pages in the website's column see a narrower
    // MediaQuery, but they are still on a big screen.
    wide: inBrowser && MediaQuery.sizeOf(context).width >= AppLayout.wide,
    child: child,
  );
}

class _WebScopeData extends InheritedWidget {
  const _WebScopeData({
    required this.inBrowser,
    required this.wide,
    required super.child,
  });

  final bool inBrowser;
  final bool wide;

  @override
  bool updateShouldNotify(_WebScopeData oldWidget) =>
      oldWidget.inBrowser != inBrowser || oldWidget.wide != wide;
}

extension WebContext on BuildContext {
  _WebScopeData? get _web =>
      dependOnInheritedWidgetOfExactType<_WebScopeData>();

  /// True on the website. Features that live only in the phone app
  /// (`AppOnly`) check it. False without a [WebScope] above: the phone app.
  bool get inBrowser => _web?.inBrowser ?? false;

  /// True on the website in a window at least [AppLayout.wide] wide, where
  /// the side bar shows. The phone app always has the phone layout.
  bool get wideWeb => _web?.wide ?? false;
}

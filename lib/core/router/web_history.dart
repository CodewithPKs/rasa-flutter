import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The browser's Back on the website does what a phone's back does: it
/// closes the open page, then the open tab, and only then leaves the site.
///
/// For that the browser keeps one history entry for the app (`bootstrap()`
/// asks for it with `SystemNavigator.selectSingleEntryHistory()`) and turns
/// Back into a pop. go_router would switch it to one entry per route, which
/// misses the pages opened with `Navigator.push`, so its reports reach the
/// address bar through here without that switch. Everything else is go_router's
/// own provider.
class SingleEntryRouteInformationProvider extends RouteInformationProvider {
  SingleEntryRouteInformationProvider._(this._inner);

  /// The one wrapper of [inner], so rebuilding the app keeps the same one.
  factory SingleEntryRouteInformationProvider(RouteInformationProvider inner) =>
      _made[inner] ??= SingleEntryRouteInformationProvider._(inner);

  static final _made = Expando<SingleEntryRouteInformationProvider>();

  final RouteInformationProvider _inner;

  @override
  RouteInformation get value => _inner.value;

  @override
  void addListener(VoidCallback listener) => _inner.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _inner.removeListener(listener);

  @override
  void routerReportsNewRouteInformation(
    RouteInformation routeInformation, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {
    SystemNavigator.routeInformationUpdated(
      uri: routeInformation.uri,
      state: routeInformation.state,
      replace: true,
    );
  }
}

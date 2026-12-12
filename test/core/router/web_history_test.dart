import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/router/web_history.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.navigation, (call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.navigation, null);
  });

  PlatformRouteInformationProvider provider(String path) =>
      PlatformRouteInformationProvider(
        initialRouteInformation: RouteInformation(uri: Uri.parse(path)),
      );

  test('one wrapper per provider, so a rebuild keeps it', () {
    final inner = provider('/home');
    expect(
      SingleEntryRouteInformationProvider(inner),
      same(SingleEntryRouteInformationProvider(inner)),
    );
    expect(
      SingleEntryRouteInformationProvider(inner),
      isNot(same(SingleEntryRouteInformationProvider(provider('/home')))),
    );
  });

  test('reads and listens through the router\'s own provider', () async {
    final inner = provider('/login');
    final web = SingleEntryRouteInformationProvider(inner);
    expect(web.value.uri.path, '/login');

    var heard = 0;
    void listener() => heard++;
    web.addListener(listener);
    await inner.didPushRouteInformation(
      RouteInformation(uri: Uri.parse('/home')),
    );
    expect(heard, 1);
    expect(web.value.uri.path, '/home');

    web.removeListener(listener);
    // The router still listens; a provider with no listener refuses pushes.
    inner.addListener(() {});
    await inner.didPushRouteInformation(
      RouteInformation(uri: Uri.parse('/login')),
    );
    expect(heard, 1);
  });

  test('keeps the one browser entry: every report replaces it', () async {
    final web = SingleEntryRouteInformationProvider(provider('/'));
    web.routerReportsNewRouteInformation(
      RouteInformation(uri: Uri.parse('/home')),
      type: RouteInformationReportingType.navigate,
    );
    await null;

    expect(calls.map((c) => c.method), ['routeInformationUpdated']);
    expect(calls.single.arguments, {
      'uri': '/home',
      'state': null,
      'replace': true,
    });
  });
}

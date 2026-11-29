/// Single source of truth for route names and paths.
enum AppRoute {
  splash('/splash'),
  login('/login'),
  locationOnboarding('/onboarding/location'),
  home('/');

  const AppRoute(this.path);

  final String path;
}

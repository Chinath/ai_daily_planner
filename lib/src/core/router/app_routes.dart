enum AppRoute {
  home('/'),
  calendar('/calendar'),
  checkIn('/check-in'),
  statistics('/statistics');

  const AppRoute(this.path);

  final String path;
}

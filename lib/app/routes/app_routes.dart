part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const HOME = _Paths.HOME;
  static const CLIENT_VISIT = _Paths.CLIENT_VISIT;
  static const AUTH = _Paths.AUTH;
  static const MENU = _Paths.MENU;
  static const MENU_WEBVIEW = _Paths.MENU_WEBVIEW;
  static const MENU_WEB = _Paths.MENU_WEB;
  static const DASHBOARD_WEB = _Paths.DASHBOARD_WEB;
}

abstract class _Paths {
  _Paths._();
  static const HOME = '/home';
  static const CLIENT_VISIT = '/client-visit';
  static const AUTH = '/auth';
  static const MENU = '/menu';
  static const MENU_WEBVIEW = '/menu-webview';
  static const MENU_WEB = '/menu-web';
  static const DASHBOARD_WEB = '/dashboard-web';
}

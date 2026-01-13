class Urls {
  static const String baseUrl = 'https://hrms.turnkeyinfotech.live/api';

  static const String login = '$baseUrl/login';
  static const String logout = '$baseUrl/logout';

  static const String attendanceCheckIn = '$baseUrl/attendance/check-in';
  static const String attendanceCheckOut = '$baseUrl/attendance/check-out';
  static const String attendanceStatus = '$baseUrl/attendance/status';
  static const String attendanceList = '$baseUrl/attendance/list';
  
  static const String clientVisitSave = '$baseUrl/client-visits/save';
  static const String clientVisitList = '$baseUrl/client-visits/list';

  static const String breakStart = '$baseUrl/breaks/start';
  static const String breakEnd = '$baseUrl/breaks/end';
  static const String breakStatus = '$baseUrl/breaks/status';
  static const String breakList = '$baseUrl/breaks/list';
}

class AuthService {
  static final Map<String, String> _admins = {
    'admin': 'admin123',
  };

  static final Map<String, String> _students = {
    'student': 'student123',
    'rahim': '12345',
    'karim': '12345',
  };

  static bool adminLogin(String username, String password) {
    return _admins.containsKey(username) && _admins[username] == password;
  }

  static bool studentLogin(String username, String password) {
    return _students.containsKey(username) && _students[username] == password;
  }
}

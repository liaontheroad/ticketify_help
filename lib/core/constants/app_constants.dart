class AppConstants {
  // API
  static const String baseUrl = String.fromEnvironment('BASE_URL', defaultValue: 'http://localhost:8080');
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String roleKey = 'user_role';

  // User Roles
  static const String roleUser = 'user';
  static const String roleHelpdesk = 'helpdesk';
  static const String roleAdmin = 'admin';

  // Ticket Status
  static const String statusOpen = 'open';
  static const String statusInProgress = 'in_progress';
  static const String statusResolved = 'resolved';
  static const String statusClosed = 'closed';

  // Priority
  static const String priorityLow = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh = 'high';
  static const String priorityCritical = 'critical';

  // Pagination
  static const int pageSize = 20;

  // File upload
  static const int maxFileSizeMB = 10;
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'];
}

class AppStrings {
  static const String appName = 'E-Ticketing Helpdesk';
  static const String login = 'Login';
  static const String logout = 'Logout';
  static const String register = 'Register';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String dashboard = 'Dashboard';
  static const String tickets = 'Tickets';
  static const String createTicket = 'Create Ticket';
  static const String notifications = 'Notifications';
  static const String profile = 'Profile';
  static const String loading = 'Loading...';
  static const String error = 'Something went wrong';
  static const String retry = 'Retry';
  static const String submit = 'Submit';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String confirm = 'Confirm';
  static const String noData = 'No data available';
}

class AppAssets {
  static const String logoPath = 'assets/images/logo.png';
  static const String splashBg = 'assets/images/splash_bg.png';
  static const String emptyTickets = 'assets/images/empty_tickets.svg';
  static const String emptyNotifications = 'assets/images/empty_notifications.svg';
}

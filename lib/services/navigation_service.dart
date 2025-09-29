
class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  final List<String> _navigationHistory = [];
  
  void addRoute(String route) {
    _navigationHistory.add(route);
    print('🧭 Navigation history: $_navigationHistory');
  }
  
  void removeLastRoute() {
    if (_navigationHistory.isNotEmpty) {
      _navigationHistory.removeLast();
    }
  }
  
  bool isBackNavigation(String currentRoute) {
    if (_navigationHistory.length < 2) return false;
    
    final previousRoute = _navigationHistory[_navigationHistory.length - 2];
    print('🧭 Checking back navigation: current=$currentRoute, previous=$previousRoute');
    
    // Simple back navigation detection based on common patterns
    final isBack = (currentRoute == '/' && previousRoute != '/') ||
                   (currentRoute == '/login' && previousRoute != '/login') ||
                   (currentRoute == '/selection' && previousRoute.startsWith('/demo')) ||
                   (currentRoute == '/selection' && previousRoute.startsWith('/character-detail'));
    
    print('🧭 Is back navigation: $isBack');
    return isBack;
  }
  
  void clearHistory() {
    _navigationHistory.clear();
  }
  
  List<String> get history => List.from(_navigationHistory);
}

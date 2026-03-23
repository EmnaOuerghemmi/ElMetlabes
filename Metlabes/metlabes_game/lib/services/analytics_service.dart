class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  bool _isInitialized = false;
  final List<AnalyticsEvent> _events = [];

  /// Initialize analytics service
  Future<void> init() async {
    if (_isInitialized) return;
    
    // TODO: Initialize analytics SDK (Firebase Analytics, etc.)
    print('Analytics Service Initialized');
    _isInitialized = true;
  }

  /// Log custom event
  void logEvent(String eventName, {Map<String, dynamic>? parameters}) {
    if (!_isInitialized) {
      print('Warning: Analytics not initialized');
      return;
    }

    final event = AnalyticsEvent(
      name: eventName,
      timestamp: DateTime.now(),
      parameters: parameters ?? {},
    );

    _events.add(event);
    print('Analytics Event: $eventName ${parameters ?? ''}');
    
    // TODO: Send to analytics service
  }

  /// Log game start
  void logGameStart({
    required String language,
    required String category,
    required int playerCount,
  }) {
    logEvent('game_start', parameters: {
      'language': language,
      'category': category,
      'player_count': playerCount,
    });
  }

  /// Log game end
  void logGameEnd({
    required int rounds,
    required int totalTime,
    required String winner,
  }) {
    logEvent('game_end', parameters: {
      'rounds': rounds,
      'total_time': totalTime,
      'winner': winner,
    });
  }

  /// Log round completion
  void logRoundComplete({
    required int roundNumber,
    required String category,
    required int playerCount,
  }) {
    logEvent('round_complete', parameters: {
      'round_number': roundNumber,
      'category': category,
      'player_count': playerCount,
    });
  }

  /// Log voting
  void logVoting({
    required String voterId,
    required int votesCount,
  }) {
    logEvent('voting', parameters: {
      'voter_id': voterId,
      'votes_count': votesCount,
    });
  }

  /// Log screen view
  void logScreenView(String screenName) {
    logEvent('screen_view', parameters: {
      'screen_name': screenName,
    });
  }

  /// Log player action
  void logPlayerAction(String action, {Map<String, dynamic>? parameters}) {
    logEvent('player_action', parameters: {
      'action': action,
      ...?parameters,
    });
  }

  /// Log error
  void logError(String error, {String? stackTrace}) {
    logEvent('error', parameters: {
      'error_message': error,
      'stack_trace': stackTrace,
    });
  }

  /// Log category selection
  void logCategorySelection(String categoryId) {
    logEvent('category_selected', parameters: {
      'category_id': categoryId,
    });
  }

  /// Log language selection
  void logLanguageSelection(String language) {
    logEvent('language_selected', parameters: {
      'language': language,
    });
  }

  /// Get all events (for debugging)
  List<AnalyticsEvent> getEvents() {
    return List.unmodifiable(_events);
  }

  /// Clear events
  void clearEvents() {
    _events.clear();
  }

  /// Set user property
  void setUserProperty(String name, String value) {
    print('User Property Set: $name = $value');
    // TODO: Set user property in analytics service
  }

  /// Set user ID
  void setUserId(String userId) {
    print('User ID Set: $userId');
    // TODO: Set user ID in analytics service
  }
}

/// Analytics Event Model
class AnalyticsEvent {
  final String name;
  final DateTime timestamp;
  final Map<String, dynamic> parameters;

  AnalyticsEvent({
    required this.name,
    required this.timestamp,
    required this.parameters,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'timestamp': timestamp.toIso8601String(),
        'parameters': parameters,
      };
}

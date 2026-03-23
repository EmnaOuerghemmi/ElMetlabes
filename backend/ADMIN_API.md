# Admin API Routes Documentation

## Overview
This document describes the admin API endpoints added to the Metlabes backend for managing administrative statistics and data.

## Authentication
All admin routes require:
1. Valid JWT token (Bearer authentication)
2. Admin role (`isAdmin: true` in User model)

## Endpoints

### 1. GET /api/admin/stats
Get comprehensive admin statistics including games, players, categories, and word packs usage.

**Access:** Private/Admin

**Response:**
```json
{
  "success": true,
  "data": {
    "overview": {
      "totalGames": 150,
      "totalPlayers": 45,
      "totalUsers": 30,
      "activeUsers": 25,
      "averageRounds": 3.5
    },
    "categoryUsage": [
      {
        "categoryId": "cat123",
        "categoryName": "Animals",
        "categoryIcon": "🐾",
        "count": 50
      }
    ],
    "packUsage": [
      {
        "packId": "pack456",
        "language": "fr",
        "difficulty": "medium",
        "categoryName": "Animals",
        "categoryIcon": "🐾",
        "count": 30
      }
    ],
    "languageStats": [
      {
        "language": "fr",
        "count": 100
      }
    ],
    "statusStats": [
      {
        "status": "finished",
        "count": 120
      }
    ],
    "recentGames": [...]
  }
}
```

### 2. GET /api/admin/dashboard
Get dashboard summary data with time-based statistics.

**Access:** Private/Admin

**Response:**
```json
{
  "success": true,
  "data": {
    "gamesToday": 5,
    "gamesThisWeek": 25,
    "gamesThisMonth": 100,
    "newUsersThisWeek": 3,
    "activeGames": 2,
    "popularCategory": {
      "name": "Animals",
      "icon": "🐾",
      "count": 15
    }
  }
}
```

### 3. GET /api/admin/games
Get all games with optional filters.

**Access:** Private/Admin

**Query Parameters:**
- `status` (optional): Filter by game state (waiting, playing, voting, finished) - maps to `gameState` field
- `categoryId` (optional): Filter by category ID
- `language` (optional): Filter by language (fr, en)
- `limit` (optional, default: 50): Maximum number of results
- `offset` (optional, default: 0): Pagination offset

**Example:**
```
GET /api/admin/games?status=finished&limit=20&offset=0
```

**Response:**
```json
{
  "success": true,
  "count": 20,
  "total": 150,
  "data": [
    {
      "id": "game123",
      "gameState": "finished",
      "language": "french",
      "currentRound": 4,
      "players": [
        {
          "playerId": "player1",
          "name": "Alice",
          "word": "chat",
          "isMetlabes": false,
          "isEliminated": false,
          "score": 10
        }
      ],
      "category": {
        "id": "cat123",
        "name": "Animals",
        "icon": "🐾"
      },
      "host": {
        "id": "user123",
        "name": "John Doe",
        "email": "john@example.com"
      },
      "createdAt": "2024-01-15T10:30:00Z"
    }
  ]
}
```

**Note:** The `players` field is a JSONB column in the Game table containing player data for that specific game. Player statistics (gamesPlayed, gamesWon, totalScore) are stored in a separate `players` table.

### 4. DELETE /api/admin/games/:id
Delete a specific game and its associated players.

**Access:** Private/Admin

**Parameters:**
- `id`: Game ID to delete

**Response:**
```json
{
  "success": true,
  "message": "Game deleted successfully"
}
```

## Frontend Integration

### AdminNotifier Methods

The `AdminNotifier` class in `lib/providers/admin_provider.dart` provides the following methods to interact with admin APIs:

#### Load Statistics
```dart
await admin.loadStats();
```
Loads comprehensive statistics from `/api/admin/stats`.

#### Load Dashboard
```dart
await admin.loadDashboard();
```
Loads dashboard summary from `/api/admin/dashboard`.

#### Load All Games
```dart
await admin.loadAllGames(
  status: 'finished',
  categoryId: 'cat123',
  language: 'french',
  limit: 50
);
```
Loads games with filters from `/api/admin/games`.

#### Delete Game
```dart
bool success = await admin.deleteGame('game123');
```
Deletes a game from the backend.

### Loading States

AdminNotifier provides loading state getters:
- `statsLoading`: Boolean indicating if stats are loading
- `dashboardLoading`: Boolean indicating if dashboard is loading
- `gamesLoading`: Boolean indicating if games are loading
- `usersLoading`: Boolean indicating if users are loading

### Error Handling

AdminNotifier provides error state:
- `statsError`: String? containing error message if stats loading failed

## UI Implementation

Admin screens automatically load data on mount:

### StatsScreen
- Loads stats in `initState()`
- Shows loading indicator while loading
- Displays error message with retry button on failure
- Provides refresh button to reload data

### AdminDashboard
- Loads stats, users, and categories in `initState()`
- Shows loading indicator for stats section
- Provides refresh button to reload all data

### UserManagementScreen
- Loads users in `initState()`
- Already implemented with refresh button

## Security Notes

1. All admin endpoints check for authentication via `auth` middleware
2. All admin endpoints check for admin role via `admin` middleware
3. Non-admin users will receive `403 Forbidden` response
4. Unauthenticated requests will receive `401 Unauthorized` response

## Example Usage

### Get Statistics
```javascript
// Request
GET http://localhost:3000/api/admin/stats
Authorization: Bearer <token>

// Response
{
  "success": true,
  "data": {
    "overview": {
      "totalGames": 150,
      "totalPlayers": 45,
      ...
    },
    ...
  }
}
```

### Filter Games
```javascript
// Request
GET http://localhost:3000/api/admin/games?status=finished&language=french&limit=10
Authorization: Bearer <token>

// Response
{
  "success": true,
  "count": 10,
  "total": 85,
  "data": [...]
}
```

## Migration Notes

### Before (Static Data)
```dart
// Stats were tracked locally in AdminNotifier
void trackGame(Game game) {
  _gamesPlayed++;
  // Local tracking only
}
```

### After (Dynamic Data)
```dart
// Stats are fetched from backend
await admin.loadStats();
final stats = admin.getStats(); // Returns backend data
```

### Backward Compatibility
The `trackGame()` method is still available but deprecated. The system now prioritizes backend data when available, falling back to local cache if API calls fail.

## Testing

To test admin endpoints, ensure:
1. User is logged in with admin role
2. JWT token is included in Authorization header
3. Backend server is running on correct port
4. Database contains sample data

## Future Improvements

Potential enhancements:
1. Real-time stats updates via WebSocket
2. Export functionality (CSV, PDF)
3. Advanced filtering and search
4. Data visualization charts
5. Caching strategy for better performance

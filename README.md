# NBA 2K26 Box Score Scanner

An iPhone app that lets you scan NBA 2K26 box scores using your camera, track your stats, and compete with friends on leaderboards!

## Features

### 📸 Box Score Scanning
- **Camera Integration**: Use your iPhone camera to scan box scores directly from your screen or photos
- **OCR Technology**: Powered by Apple's Vision framework for accurate text recognition
- **Manual Entry**: Option to manually enter or edit stats if needed
- **Photo Library**: Import box scores from your photo library

### 📊 Stats Tracking
- **Comprehensive Stats**: Track all major basketball statistics:
  - Points, Rebounds, Assists, Steals, Blocks
  - Field Goal %, 3-Point %, Free Throw %
  - Turnovers, Fouls, Minutes Played
  - Game Results (Win/Loss)
- **Career Averages**: Automatic calculation of career statistics
- **Game History**: View all your past games with detailed breakdowns
- **Visual Stats**: Beautiful charts and graphs to visualize your performance

### 🏆 Leaderboards
- **Multiple Categories**: Compete in different stat categories:
  - Points, Rebounds, Assists
  - Steals, Blocks
  - Field Goal %, 3-Point %
  - Total Wins
- **Rankings**: See where you rank against your friends
- **Real-time Updates**: Leaderboards update automatically as you and your friends add games

### 👥 Friends & Comparisons
- **Add Friends**: Connect with friends to share and compare stats
- **Head-to-Head**: Direct stat comparisons with your friends
- **Friend Profiles**: View detailed stats for each friend
- **Activity Feed**: See your friends' recent games and achievements

## Technical Details

### Built With
- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: Data persistence and management
- **Vision Framework**: OCR for box score scanning
- **AVFoundation**: Camera integration

### Requirements
- iOS 17.0 or later
- iPhone with camera
- Xcode 15.0+ (for development)

## Project Structure

```
NBA2KBoxScoreScanner/
├── Sources/
│   ├── App/
│   │   └── NBA2KBoxScannerApp.swift      # Main app entry point
│   ├── Models/
│   │   ├── Game.swift                     # Game data model
│   │   └── Friend.swift                   # Friend data model
│   ├── Views/
│   │   ├── ContentView.swift              # Main tab view
│   │   ├── StatsView.swift                # Personal stats view
│   │   ├── GameDetailView.swift           # Individual game details
│   │   ├── CameraView.swift               # Camera scanning interface
│   │   ├── ManualEntryView.swift          # Manual stat entry
│   │   ├── LeaderboardView.swift          # Leaderboard rankings
│   │   ├── FriendsView.swift              # Friends list
│   │   └── FriendDetailView.swift         # Friend comparison
│   └── Services/
│       ├── CameraService.swift            # Camera management
│       └── BoxScoreOCRService.swift       # OCR processing
└── Resources/
    └── Info.plist                         # App configuration
```

## How to Use

### Scanning a Box Score
1. Tap the camera icon in the Stats tab
2. Point your camera at the box score on your screen or a photo
3. Tap the capture button
4. The app will automatically recognize and extract stats
5. Review and confirm the detected stats
6. Save to your profile

### Manual Entry
1. From the camera view, tap the keyboard icon
2. Fill in all the stats manually
3. Save the game

### Adding Friends
1. Go to the Friends tab
2. Tap the "+" button
3. Enter your friend's name and username
4. Their stats will appear in leaderboards and comparisons

### Viewing Leaderboards
1. Navigate to the Leaderboard tab
2. Select a stat category at the top
3. See your ranking among friends
4. Your entry is highlighted in blue

## Development

### Building the App

To build this app in Xcode:

1. Open the project in Xcode 15+
2. Select your development team in the signing settings
3. Choose your target device
4. Build and run

### Data Models

**Game**: Stores individual game statistics
- Player and team information
- All basketball stats
- Computed properties for percentages

**Friend**: Stores friend information
- Name and username
- Shared games (for comparison)

**CareerStats**: Computed statistics
- Averages across all games
- Win/loss records
- Shooting percentages

## Privacy

- All data is stored locally on your device
- Camera and photo library access only used for scanning
- No data is shared with third parties
- Friend data is currently stored locally (in production, this would sync via backend)

## Future Enhancements

- [ ] Backend integration for real friend connections
- [ ] Cloud sync across devices
- [ ] Advanced analytics and trends
- [ ] Season and playoff tracking
- [ ] Export stats to CSV/PDF
- [ ] Dark mode support
- [ ] Achievements and badges
- [ ] Push notifications for friend activities

## License

This project is provided as-is for personal use.

## Support

For issues or questions, please open an issue in the GitHub repository.

---

**Note**: This app is designed to work with NBA 2K26 box scores. The OCR accuracy depends on image quality and lighting conditions.

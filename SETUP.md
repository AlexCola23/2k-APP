# Setup Instructions

Since I cannot create the actual Xcode project file (.xcodeproj), you'll need to create it manually. Here's how:

## Option 1: Create Xcode Project (Recommended)

1. **Open Xcode**
2. **Create a new project**:
   - Choose "iOS" → "App"
   - Product Name: `NBA2KBoxScoreScanner`
   - Interface: SwiftUI
   - Language: Swift
   - Storage: SwiftData
   - Click "Next" and save to a temporary location

3. **Copy the source files**:
   - Delete the default files Xcode created
   - Copy all files from `NBA2KBoxScoreScanner/Sources/` to your Xcode project
   - Make sure to add them to your target

4. **Configure the project**:
   - In Project Settings → Signing & Capabilities:
     - Select your development team
     - Ensure automatic signing is enabled
   - In Info.plist, add:
     - `NSCameraUsageDescription`: "This app needs camera access to scan NBA 2K box scores"
     - `NSPhotoLibraryUsageDescription`: "This app needs photo library access to import box score images"

5. **Build and Run**:
   - Select your target device (iPhone 15 Pro or your physical device)
   - Click Run (⌘R)

## Option 2: Use Swift Package Manager

Alternatively, you can use the existing `Package.swift` file:

1. **Open Terminal** and navigate to the project directory:
   ```bash
   cd /path/to/2k-APP
   ```

2. **Build the package**:
   ```bash
   swift build
   ```

3. **Open in Xcode**:
   ```bash
   open Package.swift
   ```

## File Structure for Xcode

Organize your files in Xcode like this:

```
NBA2KBoxScoreScanner/
├── App/
│   └── NBA2KBoxScannerApp.swift
├── Models/
│   ├── Game.swift
│   └── Friend.swift
├── Views/
│   ├── ContentView.swift
│   ├── StatsView.swift
│   ├── GameDetailView.swift
│   ├── CameraView.swift
│   ├── ManualEntryView.swift
│   ├── LeaderboardView.swift
│   ├── FriendsView.swift
│   └── FriendDetailView.swift
├── Services/
│   ├── CameraService.swift
│   └── BoxScoreOCRService.swift
└── Resources/
    └── Info.plist
```

## Required Frameworks

Make sure these frameworks are linked in your Xcode project:
- SwiftUI (automatically included)
- SwiftData (automatically included)
- Vision (add in Build Phases → Link Binary With Libraries)
- AVFoundation (add in Build Phases → Link Binary With Libraries)

## Testing the App

1. **Camera Permissions**: When you first run the app, grant camera and photo library access
2. **Scan a Box Score**: Take a screenshot of an NBA 2K box score and use the app to scan it
3. **Manual Entry**: Try entering stats manually to test all fields
4. **Add Friends**: Add sample friends to test the leaderboard
5. **View Stats**: Check that all stats calculations are correct

## Troubleshooting

### Camera not working
- Check Info.plist has camera usage description
- Verify camera permissions in iOS Settings

### OCR not accurate
- Ensure good lighting
- Keep the camera steady
- Make sure the text is clear and in focus
- You can always use manual entry mode

### Build errors
- Make sure you're using iOS 17.0+ deployment target
- Verify all frameworks are linked
- Clean build folder (Shift + ⌘ + K)

## Next Steps

Once the app is running:
1. Scan or enter your first game
2. Add some friends
3. Check the leaderboard
4. Compare stats with friends

Enjoy tracking your NBA 2K26 stats!

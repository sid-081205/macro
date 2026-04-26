# setup guide

## quick start

1. **open the project**
   ```bash
   cd macro
   open macro.xcodeproj
   ```

2. **configure signing**
   - select the `macro` target in xcode
   - go to "signing & capabilities"
   - select your apple developer team
   - xcode will automatically generate a bundle identifier

3. **run the app**
   - select your target device (iphone or simulator)
   - press cmd+r or click the play button
    - grant camera permission when prompted (for barcode scanning)

## clerk authentication setup

1. **add clerk sdk**
   - in xcode: file > add package dependencies
   - package url: `https://github.com/clerk/clerk-ios`
   - add package to the `macro` target

2. **configure native app in clerk dashboard**
   - enable native api
   - add your app's bundle id and app id prefix under native applications

3. **set publishable key**
   - open `macro/Info.plist`
   - replace `CLERK_PUBLISHABLE_KEY` value (`pk_test_REPLACE_ME`) with your real clerk publishable key

4. **add associated domain capability**
   - signing & capabilities > + capability > associated domains
   - add: `webcredentials:{YOUR_FRONTEND_API_URL}`

## first run

when you first launch the app:

1. **onboarding screen**
   - set your daily calorie target (default: 2000 kcal)
   - set your protein target (default: 150g)
   - set your carbs target (default: 250g)
   - set your fat target (default: 65g)
   - tap "continue"

2. **main dashboard**
   - you'll see your progress rings (currently at 0%)
   - tap "log food" to add your first entry

## logging food

### option 1: predefined meal
- create preset meals for foods you eat regularly
- tap "predefined meal"
- if it's your first time, tap "create preset meal"
- enter the meal name and macros
- save it for future quick logging

### option 2: manual entry
- tap "manual entry"
- enter the food name
- enter calories, protein, carbs, and fat
- optionally save as a preset for future use
- tap "add food"

### option 3: barcode scanner
- tap "scan barcode"
- point your camera at a product barcode
- the app will look up nutritional info from open food facts
- works best with uk products but supports international items
- verify the information and tap "add to diary"

## calendar heatmap

at the bottom of the main screen:
- white squares = target met (calories + protein)
- light gray = partial progress
- dark gray = no data logged
- shows last 12 weeks (84 days)

## data persistence

- all data is stored locally using swiftdata
- no cloud sync (add icloud later if needed)
- data persists between app launches
- to reset: delete and reinstall the app

## troubleshooting

### camera not working
- go to settings > macro > camera
- ensure camera access is enabled

### barcode not found
- try a different angle or better lighting
- some products may not be in the database
- use manual entry as a fallback

### app not building
- ensure you're using xcode 15+
- check that ios deployment target is set to 17.0+
- verify all swift files are included in the target

## customization ideas

want to modify the app? here are some starting points:

### change color scheme
edit the color values in each view:
- `Color(white: 0.08)` = card background
- `Color.white` = primary accent
- `Color.gray` = secondary text

### adjust target logic
modify `DailyLog` model in `Models.swift`:
```swift
existingLog.targetMet = existingLog.totalCalories >= settings.targetCalories &&
                         existingLog.totalProtein >= settings.targetProtein
```

### add more macros
extend the `MacroData` struct in `Models.swift` and update all views

### change calendar duration
in `CalendarHeatmapView.swift`, line 64:
```swift
// Change 84 to any number divisible by 7
for i in 0..<84 {
```

## tips

- log meals as you eat them for best accuracy
- create presets for your regular meals
- the barcode scanner works best in good lighting
- you can edit targets by reinstalling the app (or add a settings screen)
- water tracking and meal photos could be nice additions

## need help?

- check the code comments for implementation details
- all views are in separate files for easy navigation
- the data models are defined in `Models.swift`
- api integration is in `OpenFoodFactsService.swift`

enjoy tracking your macros! 💪

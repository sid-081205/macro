# gym tracking features

comprehensive guide to the gym section of the macro app

## overview

the gym section is accessible via the second tab in the app. it provides a complete solution for tracking workouts, weight, and body progress with a sleek, visual interface.

## features breakdown

### 1. workout logging (macro/LogWorkoutView.swift:1)

**how it works:**
- tap "log workout" on the gym dashboard
- select date (defaults to today)
- choose exercises from dropdown (multi-select):
  - chest
  - shoulders
  - back
  - biceps
  - triceps
  - run
- can select multiple exercises for combo workouts
- each exercise shows an icon and white background when selected
- instantly saves to workout calendar

**use case:**
- chest + shoulders day: select both
- full upper body: select chest, shoulders, back, biceps, triceps
- cardio day: select run

### 2. weight tracking (macro/LogWeightView.swift:1)

**how it works:**
- tap "log weight" button
- select date
- enter weight in kg
- saves to database and updates weight chart

**visual feedback:**
- line chart showing weight trend over time (last 10 entries)
- latest weight displayed in quick stats card
- smooth curve interpolation for visual appeal

### 3. body progress (macro/LogBodyProgressView.swift:1)

**how it works:**
- tap "body progress" button
- rate how "big" you're feeling (1-10 slider)
- select body parts making progress:
  - chest, shoulders, back, arms, legs, core
  - shown with green chips
- select body parts needing work:
  - same options
  - shown with orange chips
- add optional notes
- mutual exclusivity: can't be in both categories

**tracking:**
- feeling score shown in quick stats
- progress history shows recent 3 entries
- visual chips make it easy to scan progress

### 4. workout calendar (macro/WorkoutCalendarView.swift:1)

**visual design:**
- monthly calendar grid showing current month
- each day shows:
  - day number
  - colored dots for each workout type (up to 3 visible)
  - "+'' indicator if more than 3 workouts
  - today highlighted with white border
  - workout days have lighter background

**color coding:**
- chest: red
- shoulders: orange
- back: blue
- biceps: purple
- triceps: pink
- run: green

**interaction:**
- visual overview of training frequency
- easy to spot rest days
- identify training patterns

### 5. quick stats dashboard

three cards showing:
1. **weight**: latest weight entry or "--"
2. **feeling**: latest feeling score (x/10) or "--"
3. **workouts**: total workout count

### 6. weight chart

- line chart using swift charts framework
- shows last 10 weight entries
- x-axis: dates
- y-axis: weight (kg)
- smooth curve interpolation
- white line with point markers
- gray axis labels

## data models

### WorkoutEntry (macro/Models.swift:137)
```swift
- id: UUID
- date: Date (day start)
- workoutTypes: [WorkoutType] (enum array)
- timestamp: Date (actual time)
```

### WeightEntry (macro/Models.swift:163)
```swift
- id: UUID
- date: Date (day start)
- weight: Double (kg)
- timestamp: Date (actual time)
```

### BodyProgressEntry (macro/Models.swift:180)
```swift
- id: UUID
- date: Date (day start)
- feelingScore: Int (1-10)
- progressBodyParts: [BodyPart]
- needImprovementBodyParts: [BodyPart]
- notes: String
- timestamp: Date
```

## ui/ux details

### color scheme
- background: pure black (#000000)
- cards: dark gray (0.08 white)
- accents: white
- selected items: white background with black text
- progress chips: green opacity 0.3
- improvement chips: orange opacity 0.3

### typography
- all lowercase text
- sf symbols for icons
- system font with weight variations
- size hierarchy: 32pt (titles) → 20pt (headings) → 16pt (body)

### interactions
- smooth animations on selection
- visual feedback on button presses
- sheets for input forms
- date pickers in dark mode
- smooth chart animations

## usage flow

1. **first time:**
   - complete nutrition onboarding
   - tap gym tab
   - see empty state with "--" stats
   - tap "log workout" to get started

2. **daily routine:**
   - open gym tab
   - check quick stats
   - log today's workout
   - optionally log weight (weekly/daily)
   - optionally log progress (weekly)

3. **reviewing progress:**
   - scroll to weight chart (if data exists)
   - check workout calendar for patterns
   - review recent progress entries
   - see recent workouts list

## tips for tracking

**workouts:**
- log right after training while fresh
- combine exercises done in same session
- be consistent with logging

**weight:**
- weigh at same time daily (morning, post-bathroom)
- weekly weigh-ins are sufficient for trends
- don't stress daily fluctuations

**body progress:**
- log weekly or after noticeable changes
- be honest with feeling score
- use notes for specific observations
- track multiple body parts if relevant

## future enhancements

potential additions:
- exercise-specific sets/reps tracking
- personal records (PRs)
- workout duration timer
- rest day suggestions
- progress photos
- body measurements
- strength progression charts
- workout templates
- exercise library

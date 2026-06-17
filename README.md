# Postcard Weather

A SwiftUI iOS app that reimagines weather as personalized digital postcards — designed around emotional experience rather than raw data.

Submitted to Apple's Swift Student Challenge 2026.

## What it does

Instead of showing numbers and icons, Postcard Weather generates a postcard for your current location: live weather conditions rendered as a real-time Canvas animation (rain, wind, golden light) layered over a postcard aesthetic. The result feels personal and evocative rather than utilitarian.

## Screenshots

![App Preview](2.jpg)

## Tech stack

| Layer | Technology |
|-------|-----------|
| UI framework | SwiftUI |
| Async data flow | Combine |
| Weather data | WeatherKit |
| Location | CoreLocation |
| Animations | Canvas API (custom real-time rendering) |
| Targeting | iOS 17+ |

## Key features

- **Real-time weather animations** — custom Canvas-based rendering loop that reacts to live conditions (precipitation type, wind speed, cloud cover, time of day)
- **Personalized postcards** — layout and visual tone adapt to current weather; no two moments look the same
- **Landmark stamps** — location-aware stamp overlay via `LandmarkStampManager`
- **Graceful edge cases** — handles no-location-permission, offline, and unusual weather condition codes without crashing or blank screens
- **Async/await + Combine** — clean data flow from WeatherKit → state → UI with no race conditions

## Project structure

```
postcard weather/
  postcard_weatherApp.swift       # App entry point
  ContentView.swift               # Root view
  Homeview.swift                  # Main screen
  WeatherManager.swift            # WeatherKit integration
  LocationManager.swift           # CoreLocation wrapper
  PostcardView.swift              # Core postcard component
  PostcardGeneratorView.swift     # Generation flow
  PostcardResultView.swift        # Result display
  WeatherEffectCanvas..swift      # Real-time Canvas animations
  WeatherInfoOverlay.swift        # Weather data overlay
  ElegantPostcardComponents.swift # Shared postcard UI components
  SharedComponents.swift          # Reusable UI primitives
  LandmarkStampManager.swift      # Location-based stamp logic
  LandmarkStampView.swift         # Stamp rendering
  PostcardStampOverlay.swift      # Stamp overlay composition
  LaunchView.swift                # Launch screen
```

## Setup

1. Open `postcard weather.xcodeproj` in Xcode 15+
2. Set your development team in Signing & Capabilities
3. WeatherKit requires an Apple Developer account with the WeatherKit entitlement enabled
4. Build and run on a physical iPhone (WeatherKit does not work in the simulator)

## Notes

Built solo in under two weeks for the Apple Swift Student Challenge 2026. Every product decision — scope, interaction model, visual language, edge-case behavior — was made independently.

# Swift App – Route & Activity Tracker (zadanie4)

This is an iOS application built in **Swift** using **Xcode**, designed as a personal project to explore SwiftUI, data management, and AI/UX-enhanced features. The app allows users to view routes, track activities, check weather data, and export activity data. It also demonstrates asynchronous data handling, animations, and modular app architecture.

---

##  Main Features

-  **Route Management & Map View**
  - View routes on a map with detailed route cards (`RouteMapView`, `RouteCard`)
  - Explore route lists with `RoutesTileView` and `RoutesView`
  - Designed for smooth navigation and interactive map experiences

-  **Statistics & Activity Insights**
  - Summarizes user activity data (`StatsView`)
  - Provides insights into activity trends, distances, or durations
  - Supports visual feedback to help users track progress

-  **User Settings & Preferences**
  - Customize application behavior and interface (`SettingsView`, `UserSettings`)
  - Persistent storage of user preferences and app configuration

-  **Weather Integration**
  - Fetches current weather conditions using `WeatherManager`
  - Helps users plan activities based on live weather information

-  **Data Export**
  - Export routes or activity data to external files (`FileExporter`)
  - Supports integration with other tools or personal record-keeping

-  **Activity Tracking**
  - Manage user activities using `Activity`, `ActivityManager`, and `ActivityStore`
  - Store, update, and visualize activity information efficiently

-  **UI Animations**
  - Uses `LottieView` for dynamic animations and engaging visual elements
  - Enhances user experience with smooth transitions and effects
---

## Technologies

- Swift
- SwiftUI
- CoreLocation
- MapKit
- Combine
- Open-Meteo API
- Lottie (animations)
  
---

## API Integration

This app uses a public API:

- Open-Meteo API (https://open-meteo.com/)
- Provides real-time weather data based on user location

---

##  Requirements

To build and run this project you need:

- macOS with Xcode installed
- Xcode 14 or later
- Swift toolchain (included with Xcode)

##  Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/gabsboz/swift-app.git

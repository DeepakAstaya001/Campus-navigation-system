# Marwadi University Navigation Application

A comprehensive Flutter application designed for indoor navigation within Marwadi University campus. This application provides intelligent pathfinding and navigation assistance across multiple floors of the university building using A* search algorithm and interactive floor maps.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SVG](https://img.shields.io/badge/SVG-FFB13B?style=for-the-badge&logo=svg&logoColor=white)

## 📖 Overview

The Marwadi University Navigation Application is an intelligent indoor navigation system that helps students, faculty, and visitors navigate through the university's multi-story building. The app features interactive SVG-based floor plans, real-time pathfinding, and a user-friendly interface for seamless navigation experience.

## ✨ Features

### 🗺️ Interactive Floor Maps
- **Multi-floor Support**: Navigate across 7 floors (Floor 0-6) of the university building
- **SVG-based Maps**: High-quality, scalable vector graphics for clear visualization
- **Interactive Zoom & Pan**: Smooth zooming and panning capabilities with gesture controls
- **Real-time Path Visualization**: Dynamic path drawing with visual feedback

### 🎯 Smart Navigation
- **A* Pathfinding Algorithm**: Optimal route calculation between any two points
- **Location Search**: Intelligent search functionality for finding specific rooms and facilities
- **Multi-floor Navigation**: Seamless navigation across different floors using lifts
- **Room Directory**: Comprehensive database of all rooms, facilities, and landmarks

### 🏢 Comprehensive Location Database
- **Academic Rooms**: MA001-MA116, MB101-MB113 lecture halls and classrooms
- **Facilities**: Canteen, washrooms, faculty cabins, water rooms
- **Utilities**: Multiple lifts (Center Lift, MA Lift, MB Lift) for floor transitions
- **Special Areas**: MUIIR research center, various administrative offices

### 🎨 User Experience
- **Intuitive Interface**: Clean, modern design with easy-to-use controls
- **Floor Selection**: Quick floor switching with dropdown menu
- **Search Functionality**: Type-ahead search for locations with suggestions
- **Visual Path Indicators**: Clear red path lines showing the optimal route

## 🏗️ Technical Architecture

### Technology Stack
- **Framework**: Flutter 3.4.4+
- **Language**: Dart
- **Graphics**: SVG rendering with flutter_svg package
- **Navigation Algorithm**: A* search algorithm implementation
- **State Management**: StatefulWidget with setState

### Key Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_svg: ^2.0.10+1      # SVG rendering
  location: ^7.0.0             # Location services
  flutter_map: ^7.0.2          # Map functionality
  latlong2: ^0.9.1             # Geographic calculations
  collection: ^1.17.0          # Priority queue for A* algorithm
```

### Core Components
- **PathfindingScreen**: Main navigation interface
- **A* Algorithm**: Optimal pathfinding implementation
- **SVG Map Renderer**: Floor plan visualization system
- **Location Search**: Intelligent location finding system
- **Interactive Controls**: Zoom, pan, and navigation controls

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.4.4 <4.0.0)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Android/iOS device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/DeepakAstaya001/Campus-navigation-system.git
   cd Campus-navigation-system
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Building for Production

**Android APK:**
```bash
flutter build apk --release
```

**iOS (requires macOS):**
```bash
flutter build ios --release
```

## 📱 How to Use

### Basic Navigation
1. **Launch the App**: Open the Marwadi Navigation Application
2. **Select Floor**: Use the dropdown menu to choose your current floor (0-6)
3. **Choose Starting Point**: Tap the "Current Location" search bar and select your starting location
4. **Select Destination**: Tap the "Destination Location" search bar and choose where you want to go
5. **Navigate**: Press the "Navigate" button to generate the optimal path
6. **Follow the Path**: Follow the red line on the map to reach your destination

### Advanced Features
- **Zoom Controls**: Pinch to zoom in/out for detailed view
- **Pan Navigation**: Drag to move around the map
- **Search Functionality**: Type partial room names for quick location finding
- **Floor Switching**: Change floors to explore different levels of the building

## 🏢 Available Locations

### Academic Areas
- **MA Wing**: MA001 through MA116 (classrooms and lecture halls)
- **MB Wing**: MB101 through MB113 (classrooms and lecture halls)
- **Research Centers**: MUIIR MC102A (research facility)

### Facilities & Services
- **Dining**: Canteen (central dining facility)
- **Utilities**: Water rooms (MA and MB wings)
- **Washrooms**: Gender-separated facilities on each floor
- **Faculty Areas**: Faculty cabins in both wings
- **Transportation**: Multiple lift access points

### Navigation Points
- **Main Entrance**: Primary building access point
- **Lift Systems**: Center Lift, MA Lift, MB Lift for vertical navigation

## 🛠️ Development

### Project Structure
```
lib/
├── main.dart                 # App entry, navigation screen, search and path painter
├── models/
│   └── node.dart             # Grid node and priority-queue entry for A*
├── data/
│   └── floor_data.dart       # Walkable grid and room locations per floor
└── services/
    └── pathfinding.dart      # A* search over a floor grid

test/
└── pathfinding_test.dart     # Unit tests for A* and floor data

assets/
├── Floor_0.svg through Floor_6.svg  # Floor plan graphics
├── marwadi.png              # University logo
└── tiles/                   # Additional map resources
```

### Running Tests
```bash
flutter test
```
The tests check the A* search and validate the floor data: every room must be on a walkable cell and reachable from the Entrance.

### Adding or Editing a Floor
All floors currently share one corridor grid and room list in `lib/data/floor_data.dart`. To give a floor its own layout, replace its entry in `floorMatrices` / `floorLocations` and run `flutter test` to confirm every room is still reachable.

### Key Algorithms
- **A* Pathfinding**: Implements heuristic-based optimal path finding
- **Matrix Navigation**: Grid-based movement system for precise navigation
- **SVG Coordinate Mapping**: Converts grid coordinates to SVG positions

## 🤝 Contributing

We welcome contributions to improve the Marwadi University Navigation Application!

### How to Contribute
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Development Guidelines
- Follow Flutter/Dart coding standards
- Add comprehensive comments for complex algorithms
- Test thoroughly on multiple devices and screen sizes
- Update documentation for new features

## 🐛 Known Issues & Limitations

- **GPS Integration**: Currently uses manual location selection (future enhancement planned)
- **Real-time Updates**: Static floor plans (dynamic updates planned)
- **Accessibility**: Limited accessibility features (improvements planned)
- **Shared Floor Layout**: All floors use the same corridor grid, so routes on floors with a different layout may be inaccurate
- **Single-floor Routes**: Start and destination must be on the selected floor

## 🔮 Future Enhancements

- [ ] **GPS Integration**: Real-time location detection
- [ ] **Augmented Reality**: AR-based navigation overlay
- [ ] **Voice Navigation**: Audio guidance and instructions
- [ ] **Multi-language Support**: Regional language options
- [ ] **Crowd Density**: Real-time occupancy information
- [ ] **Event Integration**: Campus event locations and schedules
- [ ] **Accessibility Features**: Support for visually impaired users
- [ ] **Offline Mode**: Complete offline navigation capability

## 📄 License

This project is licensed under the MIT License.

## 📞 Support

For support, questions, or suggestions:
- **Email**: support@marwadiuniversity.ac.in
- **GitHub Issues**: [Create an issue](https://github.com/DeepakAstaya001/Campus-navigation-system/issues)
- **University Website**: [Marwadi University](https://www.marwadiuniversity.ac.in)

## 🙏 Acknowledgments

- **Marwadi University** for providing floor plans and institutional support
- **Flutter Team** for the excellent cross-platform framework
- **Open Source Community** for the amazing packages and tools
- **Contributors** who helped improve this application

---

**Built with ❤️ for Marwadi University Community**

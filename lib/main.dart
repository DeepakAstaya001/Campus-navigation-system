import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import 'data/floor_data.dart';
import 'models/node.dart';
import 'services/pathfinding.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marwadi Navigation',
      debugShowCheckedModeBanner: false,
      home: PathfindingScreen(),
    );
  }
}

class PathfindingScreen extends StatefulWidget {
  @override
  _PathfindingScreenState createState() => _PathfindingScreenState();
}

class _PathfindingScreenState extends State<PathfindingScreen> {
  bool imageLoaded = false;
  String? selectedStartLocation;
  String? selectedEndLocation;
  int selectedFloor = 0; // Selected floor

  // Set a fixed size for the map (in pixels) to maintain consistent size
  final double mapWidth = 1865.0;
  final double mapHeight = 975.0;

  // SVG file paths for each floor (0 to 6)
  final List<String> floorMaps = [
    'assets/Floor_0.svg',
    'assets/Floor_1.svg',
    'assets/Floor_2.svg',
    'assets/Floor_3.svg',
    'assets/Floor_4.svg',
    'assets/Floor_5.svg',
    'assets/Floor_6.svg',
  ];

  List<Node> path = [];
  late TransformationController _transformationController;

  @override
  void initState() {
    super.initState();
    imageLoaded = true; // Mark image as loaded
    _transformationController = TransformationController();

    // Set the initial zoom level here
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _transformationController.value = Matrix4.identity()
        ..scale(1.5); // Initial zoom level
    });
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Marwadi Navigation App',
          style: TextStyle(fontSize: 30),
        ),
      ),
      body: Column(
        children: [
          if (imageLoaded)
            Expanded(
              child: Center(
                child: Container(
                  color: Colors.grey[200],
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    minScale: 0.01, // Prevent shrinking below the original size
                    maxScale: 10.0, // Set a reasonable max zoom level
                    constrained: false, // Allows free size to avoid shrinking
                    child: Stack(
                      children: [
                        // Use a fixed size for the SVG map to ensure it doesn't shrink
                        SizedBox(
                          width: mapWidth,
                          height: mapHeight,
                          child: SvgPicture.asset(
                            floorMaps[selectedFloor], // Load the correct SVG
                            key: ValueKey(selectedFloor),
                            fit: BoxFit.cover, // Maintain aspect ratio
                          ),
                        ),
                        // CustomPaint should have the same fixed size
                        SizedBox(
                          width: mapWidth,
                          height: mapHeight,
                          child: CustomPaint(
                            painter: PathPainter(
                              path,
                              floorMatrices[selectedFloor].length,
                              floorMatrices[selectedFloor][0].length,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 10), // Add some spacing
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DropdownButton<int>(
                  value: selectedFloor,
                  hint: Text('Select Floor'),
                  items: List.generate(
                    floorCount,
                    (index) => DropdownMenuItem<int>(
                      value: index,
                      child: Text('Floor $index'),
                    ),
                  ),
                  onChanged: (int? newFloor) {
                    setState(() {
                      selectedFloor = newFloor!;
                      path = [];
                    });
                  },
                ),
              ],
            ),
          ),
          // Search bars for current and destination locations
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _buildSearchBar(
                  context,
                  'Current Location',
                  selectedStartLocation,
                  (value) {
                    setState(() {
                      selectedStartLocation = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                _buildSearchBar(
                  context,
                  'Destination Location',
                  selectedEndLocation,
                  (value) {
                    setState(() {
                      selectedEndLocation = value;
                    });
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          // Navigate button
          ElevatedButton(
            onPressed: _navigate,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
            ),
            child: Text(
              'Navigate',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  void _navigate() {
    Node? startNode = floorLocations[selectedFloor][selectedStartLocation];
    Node? endNode = floorLocations[selectedFloor][selectedEndLocation];

    if (startNode == null || endNode == null) {
      _showMessage('Please select both a current and a destination location');
      return;
    }

    List<Node> newPath =
        aStarSearch(floorMatrices[selectedFloor], startNode, endNode);
    if (newPath.isEmpty) {
      _showMessage('No route found between these locations');
    }
    setState(() {
      path = newPath; // Update the path
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // Search bar for locations
  Widget _buildSearchBar(BuildContext context, String label,
      String? selectedLocation, ValueChanged<String> onSelected) {
    return GestureDetector(
      onTap: () async {
        final selected = await showSearch<String>(
          context: context,
          delegate: LocationSearchDelegate(floorLocations[selectedFloor]),
        );
        // Back button returns '' and free text may not be a real room,
        // so only accept names that exist on this floor.
        if (selected != null &&
            floorLocations[selectedFloor].containsKey(selected)) {
          onSelected(selected);
        }
      },
      // Read-only field: avoids creating an undisposed
      // TextEditingController on every rebuild.
      child: InputDecorator(
        isEmpty: selectedLocation == null,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Icon(Icons.search),
          filled: true,
          fillColor: Colors.grey[200],
        ),
        child: Text(selectedLocation ?? ''),
      ),
    );
  }
}

class LocationSearchDelegate extends SearchDelegate<String> {
  final Map<String, Node> locations;

  LocationSearchDelegate(this.locations);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [IconButton(onPressed: () => query = '', icon: Icon(Icons.clear))];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
        onPressed: () => close(context, ''), icon: Icon(Icons.arrow_back));
  }

  @override
  Widget buildResults(BuildContext context) {
    // Show the matching rooms instead of echoing the raw query back.
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = locations.keys
        .where(
            (location) => location.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(suggestions[index]),
          onTap: () {
            close(context, suggestions[index]);
          },
        );
      },
    );
  }
}

class PathPainter extends CustomPainter {
  final List<Node> path;
  final int numRows;
  final int numCols;

  PathPainter(this.path, this.numRows, this.numCols);

  @override
  void paint(Canvas canvas, Size size) {
    if (path.isEmpty) return;

    // Calculate the width and height of each cell in the grid
    final cellWidth = size.width / numCols;
    final cellHeight = size.height / numRows;

    // Define paint for the path
    final pathPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke;

    // Define paint for highlighting the area where path is drawn
    // Draw each segment of the path
    for (int i = 0; i < path.length - 1; i++) {
      final node1 = path[i];
      final node2 = path[i + 1];

      // Calculate the center of each grid cell
      final startX = node1.col * cellWidth + cellWidth / 2;
      final startY = node1.row * cellHeight + cellHeight / 2;
      final endX = node2.col * cellWidth + cellWidth / 2;
      final endY = node2.row * cellHeight + cellHeight / 2;

      // Draw line between consecutive nodes
      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), pathPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

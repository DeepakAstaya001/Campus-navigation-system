import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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

  List<Node> aStarSearch(Node start, Node goal) {
    PriorityQueue<NodeWithCost> frontier = PriorityQueue<NodeWithCost>();
    frontier.add(NodeWithCost(0, start));

    Map<Node, Node?> cameFrom = {start: null};
    Map<Node, int> costSoFar = {start: 0};

    while (frontier.isNotEmpty) {
      Node current = frontier.removeFirst().node;

      if (current == goal) {
        List<Node> path = [];
        Node? currentNode = goal;
        while (currentNode != null) {
          path.add(currentNode);
          currentNode = cameFrom[currentNode];
        }
        return path.reversed.toList();
      }

      for (Node next in _getNeighbors(current)) {
        int newCost = costSoFar[current]! + 1;
        if (!costSoFar.containsKey(next) || newCost < costSoFar[next]!) {
          costSoFar[next] = newCost;
          int priority = newCost + _heuristic(next, goal);
          frontier.add(NodeWithCost(priority, next));
          cameFrom[next] = current;
        }
      }
    }
    return [];
  }

  int _heuristic(Node a, Node b) {
    return (a.row - b.row).abs() + (a.col - b.col).abs();
  }

  List<Node> _getNeighbors(Node node) {
    List<Node> neighbors = [];
    List<List<int>> directions = [
      [0, 1],
      [0, -1],
      [1, 0],
      [-1, 0]
    ];

    List<List<int>> matrix = floorMatrices[selectedFloor];

    for (List<int> dir in directions) {
      int newRow = node.row + dir[0];
      int newCol = node.col + dir[1];
      if (newRow >= 0 &&
          newRow < matrix.length &&
          newCol >= 0 &&
          newCol < matrix[0].length &&
          matrix[newRow][newCol] == 1) {
        neighbors.add(Node(newRow, newCol));
      }
    }

    return neighbors;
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
                    7,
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

    List<Node> newPath = aStarSearch(startNode, endNode);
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

class Node {
  final int row;
  final int col;

  Node(this.row, this.col);

  @override
  bool operator ==(Object other) {
    return other is Node && other.row == row && other.col == col;
  }

  @override
  int get hashCode => Object.hash(row, col);
}

class NodeWithCost implements Comparable<NodeWithCost> {
  final int cost;
  final Node node;

  NodeWithCost(this.cost, this.node);

  @override
  int compareTo(NodeWithCost other) {
    return cost.compareTo(other.cost);
  }
}

final List<List<List<int>>> floorMatrices = [
  [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  ],
  // Floor 1 matrix
  [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  ],
  //floor 2
  [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  ],
  //floor 3
  [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  ],
  //floor 4
  [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  ],
  //floor 5
  [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  ],
  //floor 6
  [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1],
    [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  ],
  // More floor matrices...
];

// Multi-floor locations (mapping locations to each floor)
final List<Map<String, Node>> floorLocations = [
  //location of 0 floor
  {
    'Entrance': Node(19, 9),
    'MA001': Node(18, 6),
    'MA002': Node(16, 5),
    'MA103': Node(16, 3),
    'MA104': Node(16, 2),
    'MA105': Node(18, 1),
    'MA106': Node(15, 1),
    'MA107': Node(12, 1),
    'MA108': Node(10, 1),
    'MA109': Node(7, 1),
    'MA110': Node(5, 1),
    'MA111': Node(2, 1),
    'MA112': Node(3, 2),
    'MA113': Node(3, 3),
    'MA114': Node(3, 5),
    'MA115': Node(3, 6),
    'MA116': Node(3, 8),
    'MB101': Node(18, 13),
    'MB102': Node(16, 14),
    'MB103': Node(16, 16),
    'MB104': Node(18, 18),
    'MB105': Node(15, 18),
    'MB106': Node(12, 18),
    'MB107': Node(10, 18),
    'MB108': Node(8, 18),
    'MB109': Node(5, 18),
    'MB110': Node(2, 18),
    'MB111': Node(3, 17),
    'MB112': Node(3, 14),
    'MB112A': Node(3, 13),
    'MB113': Node(3, 11),
    'Center Lift': Node(3, 9),
    'MA Lift': Node(14, 7),
    'MB Lift': Node(14, 12),
    'MUIIR MC102A': Node(8, 6),
    'MC102': Node(8, 13),
    'MA Water room': Node(8, 1),
    'MB Water room': Node(8, 18),
    'MB Faculty Cabin': Node(10, 13),
    'MA Faculty Cabin': Node(10, 6),
    'Canteen': Node(16, 6),
    'Boy WashRoom': Node(3, 10),
    'Girl WashRoom': Node(3, 9),
  },
  //location of 1 floor
  {
    'Entrance': Node(19, 9),
    'MA001': Node(18, 6),
    'MA002': Node(16, 5),
    'MA103': Node(16, 3),
    'MA104': Node(16, 2),
    'MA105': Node(18, 1),
    'MA106': Node(15, 1),
    'MA107': Node(12, 1),
    'MA108': Node(10, 1),
    'MA109': Node(7, 1),
    'MA110': Node(5, 1),
    'MA111': Node(2, 1),
    'MA112': Node(3, 2),
    'MA113': Node(3, 3),
    'MA114': Node(3, 5),
    'MA115': Node(3, 6),
    'MA116': Node(3, 8),
    'MB101': Node(18, 13),
    'MB102': Node(16, 14),
    'MB103': Node(16, 16),
    'MB104': Node(18, 18),
    'MB105': Node(15, 18),
    'MB106': Node(12, 18),
    'MB107': Node(10, 18),
    'MB108': Node(8, 18),
    'MB109': Node(5, 18),
    'MB110': Node(2, 18),
    'MB111': Node(3, 17),
    'MB112': Node(3, 14),
    'MB112A': Node(3, 13),
    'MB113': Node(3, 11),
    'Center Lift': Node(3, 9),
    'MA Lift': Node(14, 7),
    'MB Lift': Node(14, 12),
    'MUIIR MC102A': Node(8, 6),
    'MC102': Node(8, 13),
    'MA Water room': Node(8, 1),
    'MB Water room': Node(8, 18),
    'MB Faculty Cabin': Node(10, 13),
    'MA Faculty Cabin': Node(10, 6),
    'Canteen': Node(16, 6),
    'Boy WashRoom': Node(3, 10),
    'Girl WashRoom': Node(3, 9),
  },
  //location of 2 floor
  {
    'Entrance': Node(19, 9),
    'MA001': Node(18, 6),
    'MA002': Node(16, 5),
    'MA103': Node(16, 3),
    'MA104': Node(16, 2),
    'MA105': Node(18, 1),
    'MA106': Node(15, 1),
    'MA107': Node(12, 1),
    'MA108': Node(10, 1),
    'MA109': Node(7, 1),
    'MA110': Node(5, 1),
    'MA111': Node(2, 1),
    'MA112': Node(3, 2),
    'MA113': Node(3, 3),
    'MA114': Node(3, 5),
    'MA115': Node(3, 6),
    'MA116': Node(3, 8),
    'MB101': Node(18, 13),
    'MB102': Node(16, 14),
    'MB103': Node(16, 16),
    'MB104': Node(18, 18),
    'MB105': Node(15, 18),
    'MB106': Node(12, 18),
    'MB107': Node(10, 18),
    'MB108': Node(8, 18),
    'MB109': Node(5, 18),
    'MB110': Node(2, 18),
    'MB111': Node(3, 17),
    'MB112': Node(3, 14),
    'MB112A': Node(3, 13),
    'MB113': Node(3, 11),
    'Center Lift': Node(3, 9),
    'MA Lift': Node(14, 7),
    'MB Lift': Node(14, 12),
    'MUIIR MC102A': Node(8, 6),
    'MC102': Node(8, 13),
    'MA Water room': Node(8, 1),
    'MB Water room': Node(8, 18),
    'MB Faculty Cabin': Node(10, 13),
    'MA Faculty Cabin': Node(10, 6),
    'Canteen': Node(16, 6),
    'Boy WashRoom': Node(3, 10),
    'Girl WashRoom': Node(3, 9),
  },
  //location of 3 floor
  {
    'Entrance': Node(19, 9),
    'MA001': Node(18, 6),
    'MA002': Node(16, 5),
    'MA103': Node(16, 3),
    'MA104': Node(16, 2),
    'MA105': Node(18, 1),
    'MA106': Node(15, 1),
    'MA107': Node(12, 1),
    'MA108': Node(10, 1),
    'MA109': Node(7, 1),
    'MA110': Node(5, 1),
    'MA111': Node(2, 1),
    'MA112': Node(3, 2),
    'MA113': Node(3, 3),
    'MA114': Node(3, 5),
    'MA115': Node(3, 6),
    'MA116': Node(3, 8),
    'MB101': Node(18, 13),
    'MB102': Node(16, 14),
    'MB103': Node(16, 16),
    'MB104': Node(18, 18),
    'MB105': Node(15, 18),
    'MB106': Node(12, 18),
    'MB107': Node(10, 18),
    'MB108': Node(8, 18),
    'MB109': Node(5, 18),
    'MB110': Node(2, 18),
    'MB111': Node(3, 17),
    'MB112': Node(3, 14),
    'MB112A': Node(3, 13),
    'MB113': Node(3, 11),
    'Center Lift': Node(3, 9),
    'MA Lift': Node(14, 7),
    'MB Lift': Node(14, 12),
    'MUIIR MC102A': Node(8, 6),
    'MC102': Node(8, 13),
    'MA Water room': Node(8, 1),
    'MB Water room': Node(8, 18),
    'MB Faculty Cabin': Node(10, 13),
    'MA Faculty Cabin': Node(10, 6),
    'Canteen': Node(16, 6),
    'Boy WashRoom': Node(3, 10),
    'Girl WashRoom': Node(3, 9),
  },
  //location of 4 floor
  {
    'Entrance': Node(19, 9),
    'MA001': Node(18, 6),
    'MA002': Node(16, 5),
    'MA103': Node(16, 3),
    'MA104': Node(16, 2),
    'MA105': Node(18, 1),
    'MA106': Node(15, 1),
    'MA107': Node(12, 1),
    'MA108': Node(10, 1),
    'MA109': Node(7, 1),
    'MA110': Node(5, 1),
    'MA111': Node(2, 1),
    'MA112': Node(3, 2),
    'MA113': Node(3, 3),
    'MA114': Node(3, 5),
    'MA115': Node(3, 6),
    'MA116': Node(3, 8),
    'MB101': Node(18, 13),
    'MB102': Node(16, 14),
    'MB103': Node(16, 16),
    'MB104': Node(18, 18),
    'MB105': Node(15, 18),
    'MB106': Node(12, 18),
    'MB107': Node(10, 18),
    'MB108': Node(8, 18),
    'MB109': Node(5, 18),
    'MB110': Node(2, 18),
    'MB111': Node(3, 17),
    'MB112': Node(3, 14),
    'MB112A': Node(3, 13),
    'MB113': Node(3, 11),
    'Center Lift': Node(3, 9),
    'MA Lift': Node(14, 7),
    'MB Lift': Node(14, 12),
    'MUIIR MC102A': Node(8, 6),
    'MC102': Node(8, 13),
    'MA Water room': Node(8, 1),
    'MB Water room': Node(8, 18),
    'MB Faculty Cabin': Node(10, 13),
    'MA Faculty Cabin': Node(10, 6),
    'Canteen': Node(16, 6),
    'Boy WashRoom': Node(3, 10),
    'Girl WashRoom': Node(3, 9),
  },
  //location of 5 floor
  {
    'Entrance': Node(19, 9),
    'MA001': Node(18, 6),
    'MA002': Node(16, 5),
    'MA103': Node(16, 3),
    'MA104': Node(16, 2),
    'MA105': Node(18, 1),
    'MA106': Node(15, 1),
    'MA107': Node(12, 1),
    'MA108': Node(10, 1),
    'MA109': Node(7, 1),
    'MA110': Node(5, 1),
    'MA111': Node(2, 1),
    'MA112': Node(3, 2),
    'MA113': Node(3, 3),
    'MA114': Node(3, 5),
    'MA115': Node(3, 6),
    'MA116': Node(3, 8),
    'MB101': Node(18, 13),
    'MB102': Node(16, 14),
    'MB103': Node(16, 16),
    'MB104': Node(18, 18),
    'MB105': Node(15, 18),
    'MB106': Node(12, 18),
    'MB107': Node(10, 18),
    'MB108': Node(8, 18),
    'MB109': Node(5, 18),
    'MB110': Node(2, 18),
    'MB111': Node(3, 17),
    'MB112': Node(3, 14),
    'MB112A': Node(3, 13),
    'MB113': Node(3, 11),
    'Center Lift': Node(3, 9),
    'MA Lift': Node(14, 7),
    'MB Lift': Node(14, 12),
    'MUIIR MC102A': Node(8, 6),
    'MC102': Node(8, 13),
    'MA Water room': Node(8, 1),
    'MB Water room': Node(8, 18),
    'MB Faculty Cabin': Node(10, 13),
    'MA Faculty Cabin': Node(10, 6),
    'Canteen': Node(16, 6),
    'Boy WashRoom': Node(3, 10),
    'Girl WashRoom': Node(3, 9),
  },
  //location of 6 floor
  {
    'Entrance': Node(19, 9),
    'MA001': Node(18, 6),
    'MA002': Node(16, 5),
    'MA103': Node(16, 3),
    'MA104': Node(16, 2),
    'MA105': Node(18, 1),
    'MA106': Node(15, 1),
    'MA107': Node(12, 1),
    'MA108': Node(10, 1),
    'MA109': Node(7, 1),
    'MA110': Node(5, 1),
    'MA111': Node(2, 1),
    'MA112': Node(3, 2),
    'MA113': Node(3, 3),
    'MA114': Node(3, 5),
    'MA115': Node(3, 6),
    'MA116': Node(3, 8),
    'MB101': Node(18, 13),
    'MB102': Node(16, 14),
    'MB103': Node(16, 16),
    'MB104': Node(18, 18),
    'MB105': Node(15, 18),
    'MB106': Node(12, 18),
    'MB107': Node(10, 18),
    'MB108': Node(8, 18),
    'MB109': Node(5, 18),
    'MB110': Node(2, 18),
    'MB111': Node(3, 17),
    'MB112': Node(3, 14),
    'MB112A': Node(3, 13),
    'MB113': Node(3, 11),
    'Center Lift': Node(3, 9),
    'MA Lift': Node(14, 7),
    'MB Lift': Node(14, 12),
    'MUIIR MC102A': Node(8, 6),
    'MC102': Node(8, 13),
    'MA Water room': Node(8, 1),
    'MB Water room': Node(8, 18),
    'MB Faculty Cabin': Node(10, 13),
    'MA Faculty Cabin': Node(10, 6),
    'Canteen': Node(16, 6),
    'Boy WashRoom': Node(3, 10),
    'Girl WashRoom': Node(3, 9),
  },
];
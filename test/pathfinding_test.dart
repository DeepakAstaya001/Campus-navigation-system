import 'package:flutter_test/flutter_test.dart';
import 'package:practice/data/floor_data.dart';
import 'package:practice/models/node.dart';
import 'package:practice/services/pathfinding.dart';

void main() {
  group('aStarSearch', () {
    const grid = [
      [1, 1, 1],
      [0, 0, 1],
      [1, 1, 1],
    ];

    test('returns a single node when start equals goal', () {
      expect(aStarSearch(grid, Node(0, 0), Node(0, 0)), [Node(0, 0)]);
    });

    test('routes around walls', () {
      final path = aStarSearch(grid, Node(0, 0), Node(2, 0));
      expect(path, [
        Node(0, 0),
        Node(0, 1),
        Node(0, 2),
        Node(1, 2),
        Node(2, 2),
        Node(2, 1),
        Node(2, 0),
      ]);
    });

    test('returns an empty list when the goal is unreachable', () {
      const blocked = [
        [1, 0, 1],
      ];
      expect(aStarSearch(blocked, Node(0, 0), Node(0, 2)), isEmpty);
    });
  });

  group('floor data', () {
    test('every floor has a grid and a location map', () {
      expect(floorMatrices.length, floorCount);
      expect(floorLocations.length, floorCount);
    });

    test('every location sits on a walkable cell', () {
      for (int floor = 0; floor < floorCount; floor++) {
        final grid = floorMatrices[floor];
        floorLocations[floor].forEach((name, node) {
          expect(grid[node.row][node.col], 1,
              reason: '$name on floor $floor is inside a wall');
        });
      }
    });

    test('every location is reachable from the entrance', () {
      final grid = floorMatrices[0];
      final entrance = floorLocations[0]['Entrance']!;
      floorLocations[0].forEach((name, node) {
        expect(aStarSearch(grid, entrance, node), isNotEmpty,
            reason: 'no route from Entrance to $name');
      });
    });

    test('finds the shortest route from the entrance', () {
      final grid = floorMatrices[0];
      final rooms = floorLocations[0];
      // Expected step counts verified with a breadth-first search.
      final expectedSteps = {
        'Canteen': 10,
        'Center Lift': 22,
        'MA111': 25,
        'MB110': 26,
      };
      expectedSteps.forEach((name, steps) {
        final path = aStarSearch(grid, rooms['Entrance']!, rooms[name]!);
        expect(path.length - 1, steps, reason: name);
      });
    });

    test('consecutive path nodes are adjacent and walkable', () {
      final grid = floorMatrices[0];
      final rooms = floorLocations[0];
      final path = aStarSearch(grid, rooms['MA111']!, rooms['MB104']!);
      for (int i = 0; i < path.length - 1; i++) {
        final a = path[i];
        final b = path[i + 1];
        expect((a.row - b.row).abs() + (a.col - b.col).abs(), 1);
        expect(grid[b.row][b.col], 1);
      }
    });
  });
}

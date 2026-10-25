import 'package:collection/collection.dart';

import '../models/node.dart';

/// Finds the shortest path from [start] to [goal] on [grid] using A*.
///
/// Cells with value 1 are walkable. Movement is 4-directional with a
/// cost of 1 per step. Returns the path including both endpoints, or
/// an empty list when no route exists.
List<Node> aStarSearch(List<List<int>> grid, Node start, Node goal) {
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

    for (Node next in _getNeighbors(grid, current)) {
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

// Manhattan distance: admissible for 4-directional unit-cost movement.
int _heuristic(Node a, Node b) {
  return (a.row - b.row).abs() + (a.col - b.col).abs();
}

List<Node> _getNeighbors(List<List<int>> grid, Node node) {
  List<Node> neighbors = [];
  List<List<int>> directions = [
    [0, 1],
    [0, -1],
    [1, 0],
    [-1, 0]
  ];

  for (List<int> dir in directions) {
    int newRow = node.row + dir[0];
    int newCol = node.col + dir[1];
    if (newRow >= 0 &&
        newRow < grid.length &&
        newCol >= 0 &&
        newCol < grid[0].length &&
        grid[newRow][newCol] == 1) {
      neighbors.add(Node(newRow, newCol));
    }
  }

  return neighbors;
}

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

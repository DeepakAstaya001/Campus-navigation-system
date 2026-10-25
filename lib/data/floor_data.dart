import '../models/node.dart';

/// Number of floors in the building (Floor 0 to Floor 6).
const int floorCount = 7;

// Walkable grid shared by every floor: 1 = corridor, 0 = wall/room.
// All floors currently have the same corridor layout, so one grid is
// reused instead of keeping seven identical copies.
const List<List<int>> _standardFloorGrid = [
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
];

// Room entry points on the standard floor layout.
final Map<String, Node> _standardFloorLocations = {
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
};

/// Walkable grid for each floor. Replace an entry here when a floor
/// gets its own layout.
final List<List<List<int>>> floorMatrices =
    List.generate(floorCount, (_) => _standardFloorGrid);

/// Location name to grid node for each floor.
final List<Map<String, Node>> floorLocations =
    List.generate(floorCount, (_) => _standardFloorLocations);

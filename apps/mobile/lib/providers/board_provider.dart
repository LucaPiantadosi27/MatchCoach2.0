import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/board_state.dart';

final uuid = Uuid();

// provider for the current board state
final boardProvider = StateNotifierProvider<BoardNotifier, BoardState>((ref) {
  return BoardNotifier();
});

// Selected player / equipment
final selectedPlayerProvider = StateProvider<String?>((ref) => null);
final selectedEquipmentProvider = StateProvider<String?>((ref) => null);

// Interaction mode
enum InteractionMode { select, draw, addPlayerA, addPlayerB, addEquipment, remove }

final interactionModeProvider = StateProvider<InteractionMode>((ref) => InteractionMode.select);

// Drawing style
enum LineStyle { solid, dashed, dotted, arrow, curved }

final selectedLineStyleProvider = StateProvider<LineStyle>((ref) => LineStyle.solid);
final selectedColorProvider = StateProvider<Color>((ref) => Colors.white);
final selectedStrokeWidthProvider = StateProvider<double>((ref) => 3.0);
final hasArrowProvider = StateProvider<bool>((ref) => false);

// Field display
enum FieldViewMode { full, halfLeft, halfRight }

final fieldViewModeProvider = StateProvider<FieldViewMode>((ref) => FieldViewMode.full);
final showGridProvider = StateProvider<bool>((ref) => false);
final sidebarVisibleProvider = StateProvider<bool>((ref) => true);

class BoardNotifier extends StateNotifier<BoardState> {
  BoardNotifier() : super(_initialBoard());

  // History for full undo (players + paths + equipment)
  final List<BoardState> _history = [];
  static const int _maxHistory = 30;

  void _pushHistory() {
    _history.add(state);
    if (_history.length > _maxHistory) _history.removeAt(0);
  }

  static BoardState _initialBoard() {
    return const BoardState(
      name: 'Nuovo schema',
      players: [
        PlayerState(id: 'A1', team: 'A', number: 1, x: 0.2, y: 0.18, rotation: 0),
        PlayerState(id: 'A2', team: 'A', number: 2, x: 0.2, y: 0.36, rotation: 0),
        PlayerState(id: 'A3', team: 'A', number: 3, x: 0.2, y: 0.54, rotation: 0),
        PlayerState(id: 'A4', team: 'A', number: 4, x: 0.2, y: 0.72, rotation: 0),
        PlayerState(id: 'A5', team: 'A', number: 5, x: 0.2, y: 0.9, rotation: 0),
        PlayerState(id: 'B1', team: 'B', number: 1, x: 0.8, y: 0.18, rotation: 180),
        PlayerState(id: 'B2', team: 'B', number: 2, x: 0.8, y: 0.36, rotation: 180),
        PlayerState(id: 'B3', team: 'B', number: 3, x: 0.8, y: 0.54, rotation: 180),
        PlayerState(id: 'B4', team: 'B', number: 4, x: 0.8, y: 0.72, rotation: 180),
        PlayerState(id: 'B5', team: 'B', number: 5, x: 0.8, y: 0.9, rotation: 180),
      ],
    );
  }

  void beginChange() {
    _pushHistory();
  }

  void movePlayer(String id, double nx, double ny) {
    final clampedX = nx.clamp(0.0, 1.0);
    final clampedY = ny.clamp(0.0, 1.0);
    state = state.copyWith(
      players: state.players.map((p) {
        return p.id == id
            ? p.copyWith(x: clampedX, y: clampedY)
            : p;
      }).toList(),
    );
  }

  void rotatePlayer(String id, double degrees) {
    state = state.copyWith(
      players: state.players.map((p) {
        return p.id == id ? p.copyWith(rotation: degrees % 360) : p;
      }).toList(),
    );
  }

  void selectPlayer(String? id) {
    state = state.copyWith(
      players: state.players.map((p) {
        return p.copyWith(isSelected: p.id == id);
      }).toList(),
    );
  }

  void addPlayer(String team, {double? x, double? y}) {
    _pushHistory();
    final teamPlayers = state.players.where((p) => p.team == team).toList();
    final nextNumber = teamPlayers.length + 1;
    final id = '${team}_$nextNumber';
    final position = team == 'A'
        ? Offset(0.2, 0.15 * nextNumber + 0.1)
        : Offset(0.8, 0.15 * nextNumber + 0.1);
    state = state.copyWith(
      players: [
        ...state.players,
        PlayerState(
          id: id,
          team: team,
          number: nextNumber,
          x: x ?? position.dx,
          y: y ?? position.dy,
          rotation: team == 'A' ? 0 : 180,
        ),
      ],
    );
  }

  void removePlayer(String id) {
    _pushHistory();
    state = state.copyWith(
      players: state.players.where((p) => p.id != id).toList(),
    );
  }

  void resetPlayers() {
    _pushHistory();
    final initial = _initialBoard();
    state = state.copyWith(players: initial.players);
  }

  void startPath(String type, Point point, {Color? color, double? strokeWidth}) {
    _pushHistory();
    final path = DrawingPath(
      id: uuid.v4(),
      type: type,
      points: [point],
      color: color?.toARGB32().toString(),
      strokeWidth: strokeWidth,
    );
    state = state.copyWith(paths: [...state.paths, path]);
  }

  void addPointToLastPath(Point point) {
    if (state.paths.isEmpty) return;
    final last = state.paths.last;
    if (last.type == 'line' || last.type == 'arrow') {
      final updated = last.copyWith(points: [last.points.first, point]);
      state = state.copyWith(
        paths: [...state.paths.sublist(0, state.paths.length - 1), updated],
      );
    } else {
      final updated = last.copyWith(points: [...last.points, point]);
      state = state.copyWith(
        paths: [...state.paths.sublist(0, state.paths.length - 1), updated],
      );
    }
  }

  void addPath(DrawingPath path) {
    _pushHistory();
    state = state.copyWith(paths: [...state.paths, path]);
  }

  void undo() {
    if (_history.isNotEmpty) {
      final prev = _history.removeLast();
      state = state.copyWith(
        players: prev.players,
        paths: prev.paths,
        equipment: prev.equipment,
      );
    }
  }

  void clearPaths() {
    _pushHistory();
    state = state.copyWith(paths: []);
  }

  // --- Equipment ---
  void addEquipment(EquipmentType type, {double x = 0.5, double y = 0.5}) {
    _pushHistory();
    final newId = 'eq_${DateTime.now().millisecondsSinceEpoch}';
    state = state.copyWith(
      equipment: [
        ...state.equipment,
        EquipmentState(id: newId, type: type, x: x, y: y),
      ],
    );
  }

  void moveEquipment(String id, double nx, double ny) {
    state = state.copyWith(
      equipment: state.equipment.map((e) {
        return e.id == id ? e.copyWith(x: nx.clamp(0.0, 1.0), y: ny.clamp(0.0, 1.0)) : e;
      }).toList(),
    );
  }

  void rotateEquipment(String id, double rotation) {
    state = state.copyWith(
      equipment: state.equipment.map((e) {
        return e.id == id ? e.copyWith(rotation: rotation % 360) : e;
      }).toList(),
    );
  }

  void removeEquipment(String id) {
    _pushHistory();
    state = state.copyWith(
      equipment: state.equipment.where((e) => e.id != id).toList(),
    );
  }

  void updateName(String name) {
    state = state.copyWith(name: name);
  }

  void updateState(BoardState newState) {
    state = newState;
  }

  void reset() {
    _history.clear();
    state = _initialBoard();
  }
}

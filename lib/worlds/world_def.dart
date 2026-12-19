import 'package:flutter/painting.dart' show Color;
import '../art/art.dart';

enum WorldId { meadow, forest, ocean, space, creative }

enum GameId { find, color, count, shape, memory, feed, house, music }

/// Learning categories shown in the parent overview.
enum LearnCat { animals, colors, counting, shapes, memory, reasoning, creativity }

class GameInfo {
  const GameInfo(this.id, this.icon, this.cat);
  final GameId id;
  final ArtId icon;
  final LearnCat cat;
  String get nameKey => 'game_${id.name}';
  String get statKey => 'game:${id.name}';
}

const gameInfos = <GameId, GameInfo>{
  GameId.find: GameInfo(GameId.find, ArtId.cat, LearnCat.animals),
  GameId.color: GameInfo(GameId.color, ArtId.apple, LearnCat.colors),
  GameId.count: GameInfo(GameId.count, ArtId.star, LearnCat.counting),
  GameId.shape: GameInfo(GameId.shape, ArtId.triangle, LearnCat.shapes),
  GameId.memory: GameInfo(GameId.memory, ArtId.cardBack, LearnCat.memory),
  GameId.feed: GameInfo(GameId.feed, ArtId.carrot, LearnCat.reasoning),
  GameId.house: GameInfo(GameId.house, ArtId.house, LearnCat.creativity),
  GameId.music: GameInfo(GameId.music, ArtId.flower, LearnCat.creativity),
};

class WorldInfo {
  const WorldInfo(this.id, this.icon, this.color, this.games);
  final WorldId id;
  final ArtId icon;
  final Color color;
  final List<GameId> games;
  String get nameKey => 'world_${id.name}';
  String get statKey => 'world:${id.name}';
}

const worldInfos = <WorldId, WorldInfo>{
  WorldId.meadow: WorldInfo(WorldId.meadow, ArtId.sun, Color(0xFFBFE9FF), [GameId.find, GameId.color]),
  WorldId.forest: WorldInfo(WorldId.forest, ArtId.bear, Color(0xFFCFEFD0), [GameId.feed, GameId.memory]),
  WorldId.ocean: WorldInfo(WorldId.ocean, ArtId.fish, Color(0xFF9AD7FF), [GameId.shape]),
  WorldId.space: WorldInfo(WorldId.space, ArtId.rocket, Color(0xFF3B2A6E), [GameId.count]),
  WorldId.creative: WorldInfo(WorldId.creative, ArtId.butterfly, Color(0xFFFFE3F0), [GameId.house, GameId.music]),
};

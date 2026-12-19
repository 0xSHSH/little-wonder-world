import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../art/art.dart';
import '../core/app_services.dart';
import '../game/world_game.dart';
import '../localization/strings.dart';
import '../minigames/build_house.dart';
import '../minigames/color_match.dart';
import '../minigames/count_stars.dart';
import '../minigames/feed_animal.dart';
import '../minigames/find_animal.dart';
import '../minigames/memory_friends.dart';
import '../minigames/music_garden.dart';
import '../minigames/shape_builder.dart';
import '../worlds/world_def.dart';
import 'common.dart';

Widget gameFor(GameId id) {
  switch (id) {
    case GameId.find:
      return const FindAnimalGame();
    case GameId.color:
      return const ColorMatchGame();
    case GameId.count:
      return const CountStarsGame();
    case GameId.shape:
      return const ShapeBuilderGame();
    case GameId.memory:
      return const MemoryFriendsGame();
    case GameId.feed:
      return const FeedAnimalGame();
    case GameId.house:
      return const BuildHouseGame();
    case GameId.music:
      return const MusicGardenGame();
  }
}

/// A world: free play on the canvas, plus big round buttons to open its mini-games.
class WorldScreen extends StatefulWidget {
  const WorldScreen({super.key, required this.world});
  final WorldId world;
  @override
  State<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends State<WorldScreen> {
  WorldGame? game;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (game != null) return;
    final sv = AppScope.of(context);
    game = WorldGame(worldId: widget.world, audio: sv.audio, reducedMotion: sv.settings.settings.reducedMotion);
    sv.settings.recordActivity(worldInfos[widget.world]!.statKey);
  }

  @override
  Widget build(BuildContext context) {
    final sv = AppScope.of(context);
    final info = worldInfos[widget.world]!;
    final loc = sv.settings.settings.locale;
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: GameWidget(game: game!)),
        SafeArea(
          child: Stack(children: [
            const Positioned(top: 4, right: 4, child: HomeButton()),
            Positioned(
              top: 4, left: 4,
              child: Row(children: [
                for (final g in info.games)
                  BigTap(
                    label: Strings.t(loc, gameInfos[g]!.nameKey), size: 84, color: Colors.white,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => gameFor(g))),
                    child: ArtWidget(gameInfos[g]!.icon, size: 60),
                  ),
              ]),
            ),
            if (widget.world == WorldId.creative)
              Positioned(
                top: 100, right: 4,
                child: BigTap(
                  label: Strings.t(loc, 'a11y_clear'), size: 72, onTap: game!.clearStamps,
                  child: const Icon(Icons.refresh_rounded, size: 40, color: Palette.ink),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

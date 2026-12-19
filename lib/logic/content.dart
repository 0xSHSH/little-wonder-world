import 'dart:ui' show Color;
import '../art/art.dart';

class AnimalInfo {
  const AnimalInfo(this.id, this.art, {this.likes});
  final String id;
  final ArtId art;
  final String? likes; // favourite food id
  String get nameKey => 'animal_$id';
}

const animals = <AnimalInfo>[
  AnimalInfo('cat', ArtId.cat, likes: 'fish'),
  AnimalInfo('dog', ArtId.dog, likes: 'bone'),
  AnimalInfo('rabbit', ArtId.rabbit, likes: 'carrot'),
  AnimalInfo('bear', ArtId.bear, likes: 'honey'),
  AnimalInfo('fox', ArtId.fox, likes: 'berry'),
  AnimalInfo('frog', ArtId.frog),
];

AnimalInfo animalById(String id) => animals.firstWhere((a) => a.id == id);

class FoodInfo {
  const FoodInfo(this.id, this.art);
  final String id;
  final ArtId art;
  String get nameKey => 'food_$id';
}

const foods = <FoodInfo>[
  FoodInfo('fish', ArtId.fish), FoodInfo('bone', ArtId.bone), FoodInfo('carrot', ArtId.carrot),
  FoodInfo('honey', ArtId.honey), FoodInfo('berry', ArtId.berry), FoodInfo('apple', ArtId.apple),
  FoodInfo('banana', ArtId.banana),
];

FoodInfo foodById(String id) => foods.firstWhere((f) => f.id == id);

/// True when [animalId] likes [foodId]. Shared by the Feed game and the Forest free-play world.
bool likesFood(String animalId, String foodId) => animalById(animalId).likes == foodId;

class ColorInfo {
  const ColorInfo(this.id, this.color);
  final String id;
  final Color color;
  String get nameKey => 'color_$id';
}

const colorInfos = <ColorInfo>[
  ColorInfo('red', Palette.red), ColorInfo('yellow', Palette.yellow),
  ColorInfo('green', Palette.green), ColorInfo('blue', Palette.blue),
];

class ColorItem {
  const ColorItem(this.id, this.art, this.colorId);
  final String id;
  final ArtId art;
  final String colorId;
  String get nameKey => 'item_$id';
}

const colorItems = <ColorItem>[
  ColorItem('apple', ArtId.apple, 'red'), ColorItem('banana', ArtId.banana, 'yellow'),
  ColorItem('pear', ArtId.pear, 'green'), ColorItem('berry', ArtId.berry, 'blue'),
];

class ShapeInfo {
  const ShapeInfo(this.id, this.art);
  final String id;
  final ArtId art;
  String get nameKey => 'shape_$id';
}

const shapeInfos = <ShapeInfo>[
  ShapeInfo('circle', ArtId.circle), ShapeInfo('square', ArtId.square),
  ShapeInfo('triangle', ArtId.triangle), ShapeInfo('rectangle', ArtId.rectangle),
];

/// Pentatonic scale (always sounds pleasant, so there are no wrong notes).
const pentatonic = <int>[60, 62, 64, 67, 69];
const noteColors = <Color>[Palette.red, Palette.orange, Palette.yellow, Palette.green, Palette.blue];

enum Character { milo, luna, pip, bobo }

extension CharacterInfo on Character {
  ArtId get art => const {
        Character.milo: ArtId.fox, Character.luna: ArtId.rabbit,
        Character.pip: ArtId.bird, Character.bobo: ArtId.bear,
      }[this]!;
  String get nameKey => 'char_$name';
}

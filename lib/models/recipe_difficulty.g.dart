// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_difficulty.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecipeDifficultyAdapter extends TypeAdapter<RecipeDifficulty> {
  @override
  final int typeId = 1;

  @override
  RecipeDifficulty read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RecipeDifficulty.easy;
      case 1:
        return RecipeDifficulty.medium;
      case 2:
        return RecipeDifficulty.hard;
      default:
        return RecipeDifficulty.easy;
    }
  }

  @override
  void write(BinaryWriter writer, RecipeDifficulty obj) {
    switch (obj) {
      case RecipeDifficulty.easy:
        writer.writeByte(0);
        break;
      case RecipeDifficulty.medium:
        writer.writeByte(1);
        break;
      case RecipeDifficulty.hard:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecipeDifficultyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

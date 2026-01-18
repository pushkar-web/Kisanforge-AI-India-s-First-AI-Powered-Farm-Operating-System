// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_post.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CommunityPostAdapter extends TypeAdapter<CommunityPost> {
  @override
  final int typeId = 10;

  @override
  CommunityPost read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CommunityPost(
      id: fields[0] as String,
      authorId: fields[1] as String,
      authorName: fields[2] as String,
      authorAvatarUrl: fields[3] as String?,
      title: fields[4] as String,
      content: fields[5] as String,
      category: fields[6] as String,
      tags: (fields[7] as List).cast<String>(),
      imageUrls: (fields[8] as List).cast<String>(),
      likesCount: fields[9] as int,
      commentsCount: fields[10] as int,
      isLikedByUser: fields[11] as bool,
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime?,
      language: fields[14] as String,
      location: fields[15] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CommunityPost obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.authorId)
      ..writeByte(2)
      ..write(obj.authorName)
      ..writeByte(3)
      ..write(obj.authorAvatarUrl)
      ..writeByte(4)
      ..write(obj.title)
      ..writeByte(5)
      ..write(obj.content)
      ..writeByte(6)
      ..write(obj.category)
      ..writeByte(7)
      ..write(obj.tags)
      ..writeByte(8)
      ..write(obj.imageUrls)
      ..writeByte(9)
      ..write(obj.likesCount)
      ..writeByte(10)
      ..write(obj.commentsCount)
      ..writeByte(11)
      ..write(obj.isLikedByUser)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.language)
      ..writeByte(15)
      ..write(obj.location);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommunityPostAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

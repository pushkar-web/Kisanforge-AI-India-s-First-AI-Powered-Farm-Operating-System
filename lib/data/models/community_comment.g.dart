// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_comment.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CommunityCommentAdapter extends TypeAdapter<CommunityComment> {
  @override
  final int typeId = 11;

  @override
  CommunityComment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CommunityComment(
      id: fields[0] as String,
      postId: fields[1] as String,
      authorId: fields[2] as String,
      authorName: fields[3] as String,
      authorAvatarUrl: fields[4] as String?,
      content: fields[5] as String,
      likesCount: fields[6] as int,
      isLikedByUser: fields[7] as bool,
      replyToId: fields[8] as String?,
      createdAt: fields[9] as DateTime,
      isExpertReply: fields[10] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, CommunityComment obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.postId)
      ..writeByte(2)
      ..write(obj.authorId)
      ..writeByte(3)
      ..write(obj.authorName)
      ..writeByte(4)
      ..write(obj.authorAvatarUrl)
      ..writeByte(5)
      ..write(obj.content)
      ..writeByte(6)
      ..write(obj.likesCount)
      ..writeByte(7)
      ..write(obj.isLikedByUser)
      ..writeByte(8)
      ..write(obj.replyToId)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.isExpertReply);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CommunityCommentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

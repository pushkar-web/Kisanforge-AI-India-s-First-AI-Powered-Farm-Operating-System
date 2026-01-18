// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'knowledge_article.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class KnowledgeArticleAdapter extends TypeAdapter<KnowledgeArticle> {
  @override
  final int typeId = 20;

  @override
  KnowledgeArticle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return KnowledgeArticle(
      id: fields[0] as String,
      title: fields[1] as String,
      titleLocal: fields[2] as String,
      summary: fields[3] as String,
      content: fields[4] as String,
      category: fields[5] as String,
      tags: (fields[6] as List).cast<String>(),
      thumbnailUrl: fields[7] as String?,
      videoUrl: fields[8] as String?,
      readTimeMinutes: fields[9] as int,
      authorName: fields[10] as String,
      isBookmarked: fields[11] as bool,
      viewCount: fields[12] as int,
      rating: fields[13] as double,
      language: fields[14] as String,
      publishedAt: fields[15] as DateTime,
      updatedAt: fields[16] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, KnowledgeArticle obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.titleLocal)
      ..writeByte(3)
      ..write(obj.summary)
      ..writeByte(4)
      ..write(obj.content)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.tags)
      ..writeByte(7)
      ..write(obj.thumbnailUrl)
      ..writeByte(8)
      ..write(obj.videoUrl)
      ..writeByte(9)
      ..write(obj.readTimeMinutes)
      ..writeByte(10)
      ..write(obj.authorName)
      ..writeByte(11)
      ..write(obj.isBookmarked)
      ..writeByte(12)
      ..write(obj.viewCount)
      ..writeByte(13)
      ..write(obj.rating)
      ..writeByte(14)
      ..write(obj.language)
      ..writeByte(15)
      ..write(obj.publishedAt)
      ..writeByte(16)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KnowledgeArticleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

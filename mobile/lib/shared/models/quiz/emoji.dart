import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'emoji.g.dart';

@JsonSerializable()
class Emoji extends Equatable {
  @JsonKey(name: 'emoji_icon')
  final String emojiIcon;

  const Emoji({required this.emojiIcon});

  factory Emoji.fromJson(Map<String, dynamic> json) => _$EmojiFromJson(json);

  Map<String, dynamic> toJson() => _$EmojiToJson(this);

  @override
  List<Object?> get props => [emojiIcon];
}

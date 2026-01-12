import 'package:equatable/equatable.dart';
import '../../../domain/entities/tag.dart';

abstract class TagEvent extends Equatable {
  const TagEvent();

  @override
  List<Object?> get props => [];
}

class LoadTags extends TagEvent {}

class CreateTag extends TagEvent {
  final Tag tag;
  const CreateTag(this.tag);

  @override
  List<Object?> get props => [tag];
}

class DeleteTag extends TagEvent {
  final String id;
  const DeleteTag(this.id);

  @override
  List<Object?> get props => [id];
}

class TagsUpdated extends TagEvent {
  final List<Tag> tags;
  const TagsUpdated(this.tags);

  @override
  List<Object?> get props => [tags];
}

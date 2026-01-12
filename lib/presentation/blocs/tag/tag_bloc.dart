import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/tag_usecases.dart';
import 'tag_event.dart';
import 'tag_state.dart';

class TagBloc extends Bloc<TagEvent, TagState> {
  final GetTagStreamUseCase _getTags;
  final SaveTagUseCase _saveTag;
  final DeleteTagUseCase _deleteTag;

  StreamSubscription? _tagsSubscription;

  TagBloc({
    required GetTagStreamUseCase getTags,
    required SaveTagUseCase saveTag,
    required DeleteTagUseCase deleteTag,
  }) : _getTags = getTags,
       _saveTag = saveTag,
       _deleteTag = deleteTag,
       super(TagLoading()) {
    on<LoadTags>(_onLoadTags);
    on<CreateTag>(_onCreateTag);
    on<DeleteTag>(_onDeleteTag);
    on<TagsUpdated>(_onTagsUpdated);
  }

  Future<void> _onLoadTags(LoadTags event, Emitter<TagState> emit) async {
    if (state is! TagLoading) {
      emit(TagLoading());
    }

    await _tagsSubscription?.cancel();
    _tagsSubscription = _getTags().listen(
      (tags) => add(TagsUpdated(tags)),
      onError: (e) => addError(e), // Internal error handling
    );
  }

  void _onTagsUpdated(TagsUpdated event, Emitter<TagState> emit) {
    emit(TagLoaded(event.tags));
  }

  Future<void> _onCreateTag(CreateTag event, Emitter<TagState> emit) async {
    try {
      await _saveTag(event.tag);
      // No need to emit TagLoaded manually, the stream subscription handles it.
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }

  Future<void> _onDeleteTag(DeleteTag event, Emitter<TagState> emit) async {
    try {
      await _deleteTag(event.id);
      // No need to emit TagLoaded manually, the stream subscription handles it.
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _tagsSubscription?.cancel();
    return super.close();
  }
}

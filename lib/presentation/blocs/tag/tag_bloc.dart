import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/tag_usecases.dart';
import 'tag_event.dart';
import 'tag_state.dart';

class TagBloc extends Bloc<TagEvent, TagState> {
  final GetTagStreamUseCase _getTags;
  final SaveTagUseCase _saveTag;
  final DeleteTagUseCase _deleteTag;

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
  }

  Future<void> _onLoadTags(LoadTags event, Emitter<TagState> emit) async {
    emit(TagLoading());
    try {
      // RepositoryImpl에서 Stream을 반환하지만, 여기서는 1회성 로드로 처리하거나
      // StreamSubscription을 사용할 수 있습니다.
      // TodoBloc과 유사하게 Stream을 구독하는 방식이 권장되지만,
      // 현재 RepositoryImpl.getTags()는 yield로 1회성 리스트를 보냅니다.
      // 따라서 await for 또는 first로 데이터를 가져옵니다.

      final stream = _getTags();
      await emit.forEach(stream, onData: (tags) => TagLoaded(tags));
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }

  Future<void> _onCreateTag(CreateTag event, Emitter<TagState> emit) async {
    try {
      await _saveTag(event.tag);
      // 저장 후 목록 갱신을 위해 LoadTags 이벤트 호출 불필요 (Stream이 갱신해주지 않는다면 수동 갱신 필요)
      // 현재 구조상 Repository가 Stream을 계속 유지하는게 아니면 다시 Load해야 함.
      // Hive Watch를 안쓰고 있으므로 수동으로 다시 Load 이벤트를 add 하거나,
      // _onLoadTags 로직을 재사용해야 함.
      // 가장 쉬운 방법은 add(LoadTags())
      add(LoadTags());
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }

  Future<void> _onDeleteTag(DeleteTag event, Emitter<TagState> emit) async {
    try {
      await _deleteTag(event.id);
      add(LoadTags());
    } catch (e) {
      emit(TagError(e.toString()));
    }
  }
}

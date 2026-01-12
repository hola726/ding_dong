import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:ding_dong/presentation/blocs/tag/tag_bloc.dart';
import 'package:ding_dong/presentation/blocs/tag/tag_event.dart';
import 'package:ding_dong/presentation/blocs/tag/tag_state.dart';
import 'package:ding_dong/domain/usecases/tag_usecases.dart';
import 'package:ding_dong/domain/entities/tag.dart';

class MockGetTagStreamUseCase extends Mock implements GetTagStreamUseCase {}

class MockSaveTagUseCase extends Mock implements SaveTagUseCase {}

class MockDeleteTagUseCase extends Mock implements DeleteTagUseCase {}

void main() {
  late TagBloc tagBloc;
  late MockGetTagStreamUseCase mockGetTagStream;
  late MockSaveTagUseCase mockSaveTag;
  late MockDeleteTagUseCase mockDeleteTag;

  setUpAll(() {
    registerFallbackValue(
      const Tag(id: 'fake', name: 'fake', colorHex: '#000000'),
    );
  });

  setUp(() {
    mockGetTagStream = MockGetTagStreamUseCase();
    mockSaveTag = MockSaveTagUseCase();
    mockDeleteTag = MockDeleteTagUseCase();

    tagBloc = TagBloc(
      getTags: mockGetTagStream,
      saveTag: mockSaveTag,
      deleteTag: mockDeleteTag,
    );
  });

  group('TagBloc Reactive', () {
    const tTags = [Tag(id: '1', name: 'Work', colorHex: '#FF0000')];

    blocTest<TagBloc, TagState>(
      'should emit TagLoaded when stream emits initial data',
      build: () {
        when(() => mockGetTagStream()).thenAnswer((_) => Stream.value(tTags));
        return tagBloc;
      },
      act: (bloc) => bloc.add(LoadTags()),
      expect: () => [isA<TagLoaded>().having((s) => s.tags, 'tags', tTags)],
    );

    test(
      'should update state automatically when stream pushes new data',
      () async {
        final controller = StreamController<List<Tag>>();
        when(() => mockGetTagStream()).thenAnswer((_) => controller.stream);

        tagBloc.add(LoadTags());
        await Future.delayed(const Duration(milliseconds: 10));

        controller.add(tTags);
        await Future.delayed(const Duration(milliseconds: 10));

        expect(
          tagBloc.state,
          isA<TagLoaded>().having((s) => s.tags, 'tags', tTags),
        );

        const updatedTags = [
          ...tTags,
          Tag(id: '2', name: 'Home', colorHex: '#00FF00'),
        ];
        controller.add(updatedTags);
        await Future.delayed(const Duration(milliseconds: 10));

        expect(
          tagBloc.state,
          isA<TagLoaded>().having((s) => s.tags, 'tags', updatedTags),
        );

        controller.close();
      },
    );
  });
}

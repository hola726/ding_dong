import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ding_dong/presentation/blocs/tag/tag_bloc.dart';
import 'package:ding_dong/presentation/blocs/tag/tag_event.dart';
import 'package:ding_dong/presentation/blocs/tag/tag_state.dart';
import 'package:ding_dong/domain/entities/tag.dart';
import 'package:ding_dong/domain/usecases/tag_usecases.dart';

class MockGetTagStreamUseCase extends Mock implements GetTagStreamUseCase {}

class MockSaveTagUseCase extends Mock implements SaveTagUseCase {}

class MockDeleteTagUseCase extends Mock implements DeleteTagUseCase {}

class _FakeTag extends Fake implements Tag {}

void main() {
  late TagBloc tagBloc;
  late MockGetTagStreamUseCase mockGetTags;
  late MockSaveTagUseCase mockSaveTag;
  late MockDeleteTagUseCase mockDeleteTag;

  setUpAll(() {
    registerFallbackValue(_FakeTag());
  });

  setUp(() {
    mockGetTags = MockGetTagStreamUseCase();
    mockSaveTag = MockSaveTagUseCase();
    mockDeleteTag = MockDeleteTagUseCase();

    tagBloc = TagBloc(
      getTags: mockGetTags,
      saveTag: mockSaveTag,
      deleteTag: mockDeleteTag,
    );
  });

  final tTag = const Tag(id: '1', name: 'Work', colorHex: '#FF0000');

  group('TagBloc Test (Reactive)', () {
    test('initial state should be TagLoading', () {
      expect(tagBloc.state, isA<TagLoading>());
    });

    blocTest<TagBloc, TagState>(
      'emits [TagLoaded] when LoadTags is added',
      setUp: () {
        when(() => mockGetTags()).thenAnswer((_) => Stream.value([tTag]));
      },
      build: () => tagBloc,
      act: (bloc) => bloc.add(LoadTags()),
      expect: () => [
        isA<TagLoaded>().having((s) => s.tags, 'tags', [tTag]),
      ],
    );

    blocTest<TagBloc, TagState>(
      'reacts to stream updates after CreateTag',
      setUp: () {
        when(() => mockSaveTag(any())).thenAnswer((_) async => {});
        // Simulate a stream that emits initial, then update
        when(() => mockGetTags()).thenAnswer(
          (_) => Stream.fromIterable([
            [], // Initial empty
            [tTag], // After create
          ]),
        );
      },
      build: () => tagBloc,
      act: (bloc) async {
        bloc.add(LoadTags()); // Start sub
        await Future.delayed(Duration.zero);
        bloc.add(CreateTag(tTag));
      },
      expect: () => [
        isA<TagLoaded>().having((s) => s.tags, 'tags', []),
        isA<TagLoaded>().having((s) => s.tags, 'tags', [tTag]),
      ],
    );

    blocTest<TagBloc, TagState>(
      'reacts to stream updates after DeleteTag',
      setUp: () {
        when(() => mockDeleteTag(any())).thenAnswer((_) async => {});
        when(() => mockGetTags()).thenAnswer(
          (_) => Stream.fromIterable([
            [tTag], // Initial data
            [], // After delete
          ]),
        );
      },
      build: () => tagBloc,
      act: (bloc) async {
        bloc.add(LoadTags());
        await Future.delayed(Duration.zero);
        bloc.add(const DeleteTag('1'));
      },
      expect: () => [
        isA<TagLoaded>().having((s) => s.tags, 'tags', [tTag]),
        isA<TagLoaded>().having((s) => s.tags, 'tags', []),
      ],
    );
  });
}

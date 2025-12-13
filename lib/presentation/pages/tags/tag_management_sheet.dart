import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/tag.dart';
import '../../blocs/tag/tag_bloc.dart';
import '../../blocs/tag/tag_event.dart';
import '../../blocs/tag/tag_state.dart';
import '../../../core/di/service_locator.dart';

class TagManagementSheet extends StatefulWidget {
  final Function(Tag) onTagSelected;

  const TagManagementSheet({super.key, required this.onTagSelected});

  @override
  State<TagManagementSheet> createState() => _TagManagementSheetState();
}

class _TagManagementSheetState extends State<TagManagementSheet> {
  final _tagNameController = TextEditingController();
  String _selectedColorHex = '#FF6B6B'; // 기본 색상 (로즈)

  final List<String> _presetColors = [
    '#FF6B6B', // Rose (Warning)
    '#4ECDC4', // Mint (Primary)
    '#FFD93D', // Yellow
    '#1A535C', // Dark Teal
    '#F7BAA1', // Light Orange
    '#A8D0E6', // Light Blue
    '#B8A9C9', // Purple
  ];

  @override
  void dispose() {
    _tagNameController.dispose();
    super.dispose();
  }

  void _createTag(BuildContext context) {
    // context를 인자로 받아 Bloc에 접근
    final name = _tagNameController.text.trim();
    if (name.isEmpty) return;

    final newTag = Tag(
      id: const Uuid().v4(),
      name: name,
      colorHex: _selectedColorHex,
    );

    context.read<TagBloc>().add(CreateTag(newTag));
    _tagNameController.clear();
  }

  Color _hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) buffer.write('ff');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    // TagBloc을 Provider로 제공 (여기서 주입하거나 상위에서 주입)
    // 보통 Sheet는 새로운 context 트리이므로, 여기서 BlocProvider.value를 쓰거나
    // 새로 생성해서 제공해야 함. Service Locator를 사용하므로 새로 생성.
    return BlocProvider(
      create: (context) => sl<TagBloc>()..add(LoadTags()),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 핸들
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              '태그 관리',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textInk,
              ),
            ),
            const SizedBox(height: 16),

            // 새 태그 입력 및 생성
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagNameController,
                    decoration: InputDecoration(
                      hintText: '새 태그 이름...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // 색상 선택 드롭다운 또는 버튼 (여기서는 간단히 원형 버튼으로 토글? 공간상 버튼 하나로 컬러 피커 팝업은 복잡.
                // 일단 프리셋 중 랜덤 선택? 아니면 옆에 작은 팔레트 아이콘?)
                // 간단하게 구현하기 위해: 입력창 아래에 팔레트 배치.
              ],
            ),
            const SizedBox(height: 12),

            // 색상 팔레트
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _presetColors.map((hex) {
                  final isSelected = hex == _selectedColorHex;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColorHex = hex),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: _hexToColor(hex),
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: AppTheme.textInk, width: 2)
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // 생성 버튼 (BlocBuilder 필요 없음, context.read)
            BlocBuilder<TagBloc, TagState>(
              builder: (context, state) {
                return ElevatedButton(
                  onPressed: () => _createTag(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('태그 추가'),
                );
              },
            ),

            const SizedBox(height: 24),
            const Divider(),

            // 태그 목록
            SizedBox(
              height: 200, // 높이 제한
              child: BlocBuilder<TagBloc, TagState>(
                builder: (context, state) {
                  if (state is TagLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is TagLoaded) {
                    if (state.tags.isEmpty) {
                      return const Center(
                        child: Text(
                          '태그가 없습니다.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: state.tags.length,
                      itemBuilder: (context, index) {
                        final tag = state.tags[index];
                        return ListTile(
                          leading: Icon(
                            Icons.label,
                            color: _hexToColor(tag.colorHex),
                          ),
                          title: Text(tag.name),
                          onTap: () {
                            widget.onTagSelected(tag);
                            Navigator.pop(context);
                          },
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.close,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              context.read<TagBloc>().add(DeleteTag(tag.id));
                            },
                          ),
                        );
                      },
                    );
                  } else if (state is TagError) {
                    return Center(child: Text(state.message));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

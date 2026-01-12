import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/location_trigger.dart';

class LocationPickerSheet extends StatefulWidget {
  final LocationTrigger? initialTrigger;
  final Function(LocationTrigger) onLocationSelected;

  const LocationPickerSheet({
    super.key,
    this.initialTrigger,
    required this.onLocationSelected,
  });

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<LocationPickerSheet> {
  // 프리셋 위치 목록 (서울 기준 예시 좌표)
  final List<LocationPreset> _presets = [
    LocationPreset(
      name: '집',
      icon: Icons.home_rounded,
      latitude: 37.5665, // 서울 시청 부근
      longitude: 126.9780,
    ),
    LocationPreset(
      name: '회사',
      icon: Icons.business_rounded,
      latitude: 37.4979, // 강남역 부근
      longitude: 127.0276,
    ),
    LocationPreset(
      name: '헬스장',
      icon: Icons.fitness_center_rounded,
      latitude: 37.5116,
      longitude: 127.0591,
    ),
    LocationPreset(
      name: '카페',
      icon: Icons.coffee_rounded,
      latitude: 37.5446,
      longitude: 127.0559,
    ),
  ];

  LocationPreset? _selectedPreset;
  bool _triggersOnEnter = true; // true: 도착 시, false: 출발 시

  final _searchController = TextEditingController();
  List<SearchResult> _searchResults = [];
  bool _isSearching = false;
  SearchResult? _selectedSearchResult;

  @override
  void initState() {
    super.initState();
    if (widget.initialTrigger != null) {
      // 기존 설정이 있다면 복원 시도
      _triggersOnEnter = widget.initialTrigger!.triggersOnEnter;
      // 좌표로 프리셋 찾기 (단순 비교)
      try {
        _selectedPreset = _presets.firstWhere(
          (p) =>
              p.latitude == widget.initialTrigger!.latitude &&
              p.longitude == widget.initialTrigger!.longitude,
        );
      } catch (_) {
        // 프리셋에 없는 좌표면 '사용자 지정'으로 처리해야 하나, 여기선 일단 프리셋만 다룸
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchPlaces(String query) async {
    if (query.length < 2) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isSearching = true);

    try {
      final response = await http.get(
        Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=5&addressdetails=1',
        ),
        headers: {'User-Agent': 'DingDongApp'},
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          _searchResults = data
              .map((json) => SearchResult.fromJson(json))
              .toList();
        });
      }
    } catch (e) {
      debugPrint('Search error: $e');
    } finally {
      setState(() => _isSearching = false);
    }
  }

  void _submit() {
    if (_selectedPreset == null && _selectedSearchResult == null) return;

    final trigger = _selectedSearchResult != null
        ? LocationTrigger(
            latitude: _selectedSearchResult!.latitude,
            longitude: _selectedSearchResult!.longitude,
            radius: 200,
            triggersOnEnter: _triggersOnEnter,
            address: _selectedSearchResult!.displayName,
          )
        : LocationTrigger(
            latitude: _selectedPreset!.latitude,
            longitude: _selectedPreset!.longitude,
            radius: 200, // 기본 반경 200m
            triggersOnEnter: _triggersOnEnter,
            address: _selectedPreset!.name, // 주소 대신 장소명 사용
          );

    widget.onLocationSelected(trigger);
    Navigator.pop(context); // 닫기
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
            '위치 설정',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textInk,
            ),
          ),
          const SizedBox(height: 24),

          // 검색창 추가
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '장소 검색 (예: 강남역)',
                hintStyle: TextStyle(
                  color: AppTheme.textInk.withValues(alpha: 0.4),
                ),
                border: InputBorder.none,
                icon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
              onChanged: (val) => _searchPlaces(val),
            ),
          ),

          if (_searchResults.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _searchResults.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final result = _searchResults[index];
                  final isSelected = _selectedSearchResult == result;
                  return ListTile(
                    dense: true,
                    title: Text(
                      result.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: AppTheme.primaryGreen)
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedSearchResult = result;
                        _selectedPreset = null; // 프리셋 해제
                        _searchResults = [];
                        _searchController.text = result.displayName;
                      });
                    },
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 24),

          // 1. 장소 선택 (프리셋)
          Text(
            '장소',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textInk.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _presets.map((preset) {
              final isSelected = _selectedPreset == preset;
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedPreset = preset;
                    _selectedSearchResult = null; // 검색 결과 해제
                    _searchController.clear();
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                        : Colors.grey[100],
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : Colors.transparent,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        preset.icon,
                        color: isSelected
                            ? AppTheme.primaryGreen
                            : AppTheme.textInk.withValues(alpha: 0.5),
                        size: 28,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        preset.name,
                        style: TextStyle(
                          color: isSelected
                              ? AppTheme.primaryGreen
                              : AppTheme.textInk.withValues(alpha: 0.8),
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          // 2. 트리거 조건
          Text(
            '조건',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textInk.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _TriggerOption(
                  label: '도착할 때',
                  icon: Icons.login_rounded,
                  isSelected: _triggersOnEnter,
                  onTap: () => setState(() => _triggersOnEnter = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TriggerOption(
                  label: '출발할 때',
                  icon: Icons.logout_rounded,
                  isSelected: !_triggersOnEnter,
                  onTap: () => setState(() => _triggersOnEnter = false),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // 저장 버튼
          ElevatedButton(
            onPressed:
                (_selectedPreset == null && _selectedSearchResult == null)
                ? null
                : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey[300],
              padding: const EdgeInsets.symmetric(vertical: 16),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              '설정 완료',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _TriggerOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TriggerOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryGreen.withValues(alpha: 0.1)
              : Colors.grey[100],
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? AppTheme.primaryGreen
                  : AppTheme.textInk.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? AppTheme.primaryGreen
                    : AppTheme.textInk.withValues(alpha: 0.8),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LocationPreset {
  final String name;
  final IconData icon;
  final double latitude;
  final double longitude;

  LocationPreset({
    required this.name,
    required this.icon,
    required this.latitude,
    required this.longitude,
  });
}

class SearchResult {
  final String displayName;
  final double latitude;
  final double longitude;

  SearchResult({
    required this.displayName,
    required this.latitude,
    required this.longitude,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      displayName: json['display_name'] ?? '알 수 없는 장소',
      latitude: double.parse(json['lat']),
      longitude: double.parse(json['lon']),
    );
  }
}

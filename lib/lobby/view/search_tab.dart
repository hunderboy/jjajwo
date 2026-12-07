import 'package:flutter/material.dart';

import 'package:jjajwo/common/layout/default_layout.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 검색 탭 (예시 화면)
class SearchTab extends StatelessWidget {
  const SearchTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultLayout(
      title: context.l10n.tabSearch,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: context.l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true, // fillColor 는 AppTheme.inputDecorationTheme 에서 지정
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  context.l10n.searchEmpty,
                  style: TextStyle(color: context.colors.textTertiary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

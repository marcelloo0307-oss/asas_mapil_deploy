import 'package:flutter/material.dart';
import '../services/language_service.dart';
import '../theme/app_theme.dart';

class LanguageToggle extends StatelessWidget {
  final bool compact;
  const LanguageToggle({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final langService = LanguageService();
    return ListenableBuilder(
      listenable: langService,
      builder: (context, _) {
        final isEn = langService.isEnglish;
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEAD8C0), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildChip(
                label: 'EN',
                selected: isEn,
                compact: compact,
                onTap: () => langService.setLanguage(AppLanguage.en),
              ),
              _buildChip(
                label: 'ID',
                selected: !isEn,
                compact: compact,
                onTap: () => langService.setLanguage(AppLanguage.id),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required bool compact,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 11,
          vertical: compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: compact ? 11 : 12,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : AppTheme.darkBrown,
          ),
        ),
      ),
    );
  }
}

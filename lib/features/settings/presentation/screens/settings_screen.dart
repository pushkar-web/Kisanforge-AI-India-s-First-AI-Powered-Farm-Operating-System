/// KisanForge AI - Settings Screen
/// App settings with dark mode, language, and preferences

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// Theme mode provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.light) {
    _loadTheme();
  }

  void _loadTheme() {
    final box = Hive.box('app_settings');
    final isDark = box.get('dark_mode', defaultValue: false) as bool;
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final box = Hive.box('app_settings');
    await box.put('dark_mode', mode == ThemeMode.dark);
    state = mode;
  }

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await setThemeMode(newMode);
  }
}

/// Language provider
final languageProvider = StateNotifierProvider<LanguageNotifier, String>((ref) {
  return LanguageNotifier();
});

class LanguageNotifier extends StateNotifier<String> {
  LanguageNotifier() : super('en') {
    _loadLanguage();
  }

  void _loadLanguage() {
    final box = Hive.box('app_settings');
    final lang = box.get('language', defaultValue: 'en') as String;
    state = lang;
  }

  Future<void> setLanguage(String languageCode) async {
    final box = Hive.box('app_settings');
    await box.put('language', languageCode);
    state = languageCode;
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final language = ref.watch(languageProvider);

    return Scaffold(
      backgroundColor: AppTheme.slate50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.slate100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.arrow_back, color: AppTheme.slate700, size: 20),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: TextStyle(
                color: AppTheme.slate800,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            Text(
              'सेटिंग्ज',
              style: TextStyle(
                color: AppTheme.slate500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appearance Section
            _buildSectionHeader('Appearance', 'दिसावट'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildSwitchTile(
                  icon: Icons.dark_mode_rounded,
                  iconColor: Colors.indigo,
                  title: 'Dark Mode',
                  subtitle: 'डार्क मोड सक्षम करा',
                  value: themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    ref.read(themeModeProvider.notifier).toggleTheme();
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Language Section
            _buildSectionHeader('Language', 'भाषा'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildLanguageTile(
                  context,
                  currentLanguage: language,
                  onLanguageSelected: (lang) {
                    ref.read(languageProvider.notifier).setLanguage(lang);
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Notifications Section
            _buildSectionHeader('Notifications', 'सूचना'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildSwitchTile(
                  icon: Icons.notifications_active_rounded,
                  iconColor: AppTheme.primaryGreen,
                  title: 'Push Notifications',
                  subtitle: 'Get alerts for weather and tasks',
                  value: true,
                  onChanged: (value) {},
                ),
                const Divider(height: 1),
                _buildSwitchTile(
                  icon: Icons.water_drop_rounded,
                  iconColor: Colors.blue,
                  title: 'Irrigation Reminders',
                  subtitle: 'Daily irrigation schedule alerts',
                  value: true,
                  onChanged: (value) {},
                ),
                const Divider(height: 1),
                _buildSwitchTile(
                  icon: Icons.trending_up_rounded,
                  iconColor: Colors.orange,
                  title: 'Market Price Alerts',
                  subtitle: 'When prices change significantly',
                  value: false,
                  onChanged: (value) {},
                ),
                const Divider(height: 1),
                _buildSwitchTile(
                  icon: Icons.cloud_rounded,
                  iconColor: Colors.indigo,
                  title: 'Weather Warnings',
                  subtitle: 'Severe weather alerts',
                  value: true,
                  onChanged: (value) {},
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Data & Storage Section
            _buildSectionHeader('Data & Storage', 'डेटा आणि संचयन'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildActionTile(
                  icon: Icons.sync_rounded,
                  iconColor: AppTheme.primaryGreen,
                  title: 'Sync Now',
                  subtitle: 'Last synced: 2 hours ago',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Syncing data...'),
                        backgroundColor: AppTheme.primaryGreen,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _buildActionTile(
                  icon: Icons.delete_outline_rounded,
                  iconColor: Colors.red,
                  title: 'Clear Cache',
                  subtitle: 'Free up storage space',
                  onTap: () {
                    _showClearCacheDialog(context);
                  },
                ),
                const Divider(height: 1),
                _buildActionTile(
                  icon: Icons.download_rounded,
                  iconColor: Colors.blue,
                  title: 'Offline Data',
                  subtitle: 'Manage downloaded content',
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 24),

            // About Section
            _buildSectionHeader('About', 'बद्दल'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildActionTile(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppTheme.slate600,
                  title: 'App Version',
                  subtitle: '1.0.0 (Build 1)',
                  onTap: () {},
                  showArrow: false,
                ),
                const Divider(height: 1),
                _buildActionTile(
                  icon: Icons.description_outlined,
                  iconColor: AppTheme.slate600,
                  title: 'Terms of Service',
                  subtitle: null,
                  onTap: () {},
                ),
                const Divider(height: 1),
                _buildActionTile(
                  icon: Icons.privacy_tip_outlined,
                  iconColor: AppTheme.slate600,
                  title: 'Privacy Policy',
                  subtitle: null,
                  onTap: () {},
                ),
                const Divider(height: 1),
                _buildActionTile(
                  icon: Icons.help_outline_rounded,
                  iconColor: AppTheme.slate600,
                  title: 'Help & Support',
                  subtitle: null,
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Logout Button
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: OutlinedButton.icon(
                onPressed: () {
                  _showLogoutDialog(context);
                },
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String titleLocal) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.slate800,
              ),
            ),
            Text(
              titleLocal,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.slate500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.slate800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.slate500,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primaryGreen,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.slate800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.slate500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (showArrow)
              Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.slate400,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageTile(
    BuildContext context, {
    required String currentLanguage,
    required Function(String) onLanguageSelected,
  }) {
    final languages = {
      'en': 'English',
      'hi': 'हिंदी',
      'mr': 'मराठी',
      'ta': 'தமிழ்',
      'te': 'తెలుగు',
      'kn': 'ಕನ್ನಡ',
      'gu': 'ગુજરાતી',
    };

    return InkWell(
      onTap: () {
        _showLanguageDialog(context, currentLanguage, languages, onLanguageSelected);
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.translate_rounded,
                color: AppTheme.primaryGreen,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Language',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.slate800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    languages[currentLanguage] ?? 'English',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.slate400,
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    String currentLanguage,
    Map<String, String> languages,
    Function(String) onLanguageSelected,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.slate300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Select Language',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.slate800,
              ),
            ),
            const SizedBox(height: 16),
            ...languages.entries.map((entry) {
              final isSelected = entry.key == currentLanguage;
              return ListTile(
                onTap: () {
                  onLanguageSelected(entry.key);
                  Navigator.pop(context);
                },
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryGreen
                        : AppTheme.slate100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      entry.key.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppTheme.slate600,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  entry.value,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppTheme.primaryGreen : AppTheme.slate700,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check_circle, color: AppTheme.primaryGreen)
                    : null,
              );
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Cache'),
        content: const Text(
          'This will clear cached data. Your saved information will remain safe.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.slate600),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Cache cleared successfully'),
                  backgroundColor: AppTheme.primaryGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => Consumer(
        builder: (context, ref, _) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppTheme.slate600),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await ref.read(authNotifierProvider.notifier).signOut();
                if (context.mounted) {
                  context.go('/auth/login');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Logout', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

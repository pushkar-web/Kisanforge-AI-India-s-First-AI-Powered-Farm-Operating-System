/// KisanForge AI - App Drawer
/// Navigation drawer with all features and user profile

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header with User Profile
          _buildHeader(context),
          
          // Menu Items
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Features
                  _buildSectionTitle('Main Features'),
                  _buildMenuItem(
                    context,
                    icon: Icons.home_rounded,
                    label: 'Dashboard',
                    subtitle: 'मुख्यपृष्ठ',
                    color: AppTheme.primaryGreen,
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/dashboard');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.medical_services_rounded,
                    label: 'Crop Doctor',
                    subtitle: 'पीक डॉक्टर',
                    color: Colors.red[400]!,
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/crop-doctor');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.storefront_rounded,
                    label: 'Market Mandi',
                    subtitle: 'बाजार मंडी',
                    color: Colors.orange,
                    onTap: () {
                      Navigator.pop(context);
                      context.go('/market');
                    },
                  ),
                  
                  const Divider(height: 24),
                  
                  // New Features
                  _buildSectionTitle('New Features'),
                  _buildMenuItem(
                    context,
                    icon: Icons.people_rounded,
                    label: 'Community',
                    subtitle: 'समुदाय',
                    color: AppTheme.primaryGreen,
                    badge: 'NEW',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/community');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.calendar_month_rounded,
                    label: 'Crop Calendar',
                    subtitle: 'पीक दिनदर्शिका',
                    color: Colors.blue,
                    badge: 'NEW',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/calendar');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.cloud_rounded,
                    label: 'Weather Hub',
                    subtitle: 'हवामान केंद्र',
                    color: Colors.indigo,
                    badge: 'NEW',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/weather');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.inventory_2_rounded,
                    label: 'Farm Inventory',
                    subtitle: 'शेती साठा',
                    color: Colors.teal,
                    badge: 'NEW',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/inventory');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.menu_book_rounded,
                    label: 'Knowledge Base',
                    subtitle: 'ज्ञान भांडार',
                    color: Colors.purple,
                    badge: 'NEW',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/knowledge');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.emoji_events_rounded,
                    label: 'Achievements',
                    subtitle: 'उपलब्धी',
                    color: Colors.amber[700]!,
                    badge: 'NEW',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/achievements');
                    },
                  ),
                  
                  const Divider(height: 24),
                  
                  // Tools & Settings
                  _buildSectionTitle('Tools & Settings'),
                  _buildMenuItem(
                    context,
                    icon: Icons.smart_toy_rounded,
                    label: 'AI Assistant',
                    subtitle: 'AI सहाय्यक',
                    color: Colors.deepPurple,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/chat');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.notifications_rounded,
                    label: 'Notifications',
                    subtitle: 'सूचना',
                    color: Colors.pink,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/notifications');
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    subtitle: 'सेटिंग्ज',
                    color: AppTheme.slate600,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/settings');
                    },
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          
          // Footer
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryGreen,
            AppTheme.primaryGreen.withGreen(180),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '🧑‍🌾',
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'राजेश पाटील',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            '🌾',
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Level 5 • 2,650 XP',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  context.push('/profile');
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Farm Stats
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStatChip('🌱', '3 Farms'),
                const SizedBox(width: 12),
                _buildStatChip('📊', '15 Acres'),
                const SizedBox(width: 12),
                _buildStatChip('🏆', '8 Badges'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String emoji, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppTheme.slate400,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    String? badge,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.slate800,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.slate500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.primaryGreen, Colors.teal],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.slate300,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.slate50,
          border: Border(
            top: BorderSide(color: AppTheme.slate100),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.eco_rounded,
                color: AppTheme.primaryGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'KisanForge AI',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppTheme.slate800,
                    ),
                  ),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.slate500,
                    ),
                  ),
                ],
              ),
            ),
            const Text(
              '🇮🇳',
              style: TextStyle(fontSize: 24),
            ),
          ],
        ),
      ),
    );
  }
}

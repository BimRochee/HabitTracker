import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../providers/habit_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';
import '../services/log_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  bool _notificationsEnabled = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // In a real app, you would load these from SharedPreferences
    setState(() {
      _notificationsEnabled = true;
    });
  }

  Future<void> _saveSettings() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // In a real app, you would save these to SharedPreferences
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Settings saved successfully!'),
            backgroundColor: AppTheme.primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.smallRadius),
            ),
          ),
        );
      }
    } catch (e) {
      LogService.error('Failed to save settings', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save settings: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.smallRadius),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppTheme.getSurfaceColor(
              Theme.of(context).brightness,
            ),
            title: Text(
              'Clear All Data',
              style: TextStyle(
                color: AppTheme.getTextColor(Theme.of(context).brightness),
              ),
            ),
            content: Text(
              'This will permanently delete all your habits and progress data. This action cannot be undone.',
              style: TextStyle(
                color: AppTheme.getTextSecondaryColor(
                  Theme.of(context).brightness,
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete All'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Delete all habits
        if (!mounted) return;
        final habitProvider = context.read<HabitProvider>();
        final habitsToDelete = List.from(habitProvider.habits);
        for (final habit in habitsToDelete) {
          if (!mounted) return;
          await habitProvider.deleteHabit(habit.id!);
        }

        // Cancel all notifications
        await NotificationService.cancelAllReminders();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('All data cleared successfully!'),
              backgroundColor: AppTheme.primaryColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.smallRadius),
              ),
            ),
          );
        }
      } catch (e) {
        LogService.error('Failed to clear data', e);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to clear data: ${e.toString()}'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.smallRadius),
              ),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          backgroundColor: AppTheme.getBackgroundColor(
            themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
          ),
          body: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                  child: Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.getTextColor(
                        Theme.of(context).brightness,
                      ),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                sliver: AnimationLimiter(
                  child: SliverList(
                    delegate: SliverChildListDelegate([
                      // Notifications Section
                      AnimationConfiguration.staggeredList(
                        position: 0,
                        duration: AppTheme.mediumAnimation,
                        child: SlideAnimation(
                          horizontalOffset: 50.0,
                          child: FadeInAnimation(
                            child: _buildSection(
                              title: 'Notifications',
                              icon: Icons.notifications_rounded,
                              children: [
                                _buildSwitchTile(
                                  title: 'Enable Notifications',
                                  subtitle: 'Receive reminders for your habits',
                                  value: _notificationsEnabled,
                                  onChanged: (value) {
                                    setState(() {
                                      _notificationsEnabled = value;
                                    });
                                    _saveSettings();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppTheme.largeSpacing),

                      // Appearance Section
                      AnimationConfiguration.staggeredList(
                        position: 1,
                        duration: AppTheme.mediumAnimation,
                        child: SlideAnimation(
                          horizontalOffset: 50.0,
                          child: FadeInAnimation(
                            child: Consumer<ThemeProvider>(
                              builder: (context, themeProvider, child) {
                                return _buildSection(
                                  title: 'Appearance',
                                  icon: Icons.palette_rounded,
                                  children: [
                                    _buildThemeSelector(themeProvider),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppTheme.largeSpacing),

                      // Data Section
                      AnimationConfiguration.staggeredList(
                        position: 2,
                        duration: AppTheme.mediumAnimation,
                        child: SlideAnimation(
                          horizontalOffset: 50.0,
                          child: FadeInAnimation(
                            child: _buildSection(
                              title: 'Data',
                              icon: Icons.storage_rounded,
                              children: [
                                _buildListTile(
                                  title: 'Export Data',
                                  subtitle: 'Export your habits and progress',
                                  icon: Icons.download_rounded,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Export feature coming soon!',
                                        ),
                                        backgroundColor: AppTheme.primaryColor,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                ),
                                _buildListTile(
                                  title: 'Import Data',
                                  subtitle: 'Import habits from backup',
                                  icon: Icons.upload_rounded,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Import feature coming soon!',
                                        ),
                                        backgroundColor: AppTheme.primaryColor,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                ),
                                _buildListTile(
                                  title: 'Clear All Data',
                                  subtitle: 'Permanently delete all data',
                                  icon: Icons.delete_forever_rounded,
                                  iconColor: Colors.red,
                                  onTap: _clearAllData,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppTheme.largeSpacing),

                      // About Section
                      AnimationConfiguration.staggeredList(
                        position: 3,
                        duration: AppTheme.mediumAnimation,
                        child: SlideAnimation(
                          horizontalOffset: 50.0,
                          child: FadeInAnimation(
                            child: _buildSection(
                              title: 'About',
                              icon: Icons.info_rounded,
                              children: [
                                _buildListTile(
                                  title: 'App Version',
                                  subtitle: '1.0.0',
                                  icon: Icons.info_outline_rounded,
                                  onTap: null,
                                ),
                                _buildListTile(
                                  title: 'Privacy Policy',
                                  subtitle: 'Learn how we protect your data',
                                  icon: Icons.privacy_tip_rounded,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Privacy policy coming soon!',
                                        ),
                                        backgroundColor: AppTheme.primaryColor,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                ),
                                _buildListTile(
                                  title: 'Terms of Service',
                                  subtitle: 'Read our terms and conditions',
                                  icon: Icons.description_rounded,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Terms of service coming soon!',
                                        ),
                                        backgroundColor: AppTheme.primaryColor,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Loading indicator
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.all(AppTheme.mediumSpacing),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),

                      // Bottom padding
                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeSelector(ThemeProvider themeProvider) {
    return Column(
      children: [
        _buildListTile(
          title: 'Theme Mode',
          subtitle: themeProvider.themeModeName,
          icon:
              themeProvider.isDarkMode
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
          onTap: () => _showThemeDialog(themeProvider),
        ),
      ],
    );
  }

  Future<void> _showThemeDialog(ThemeProvider themeProvider) async {
    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppTheme.getSurfaceColor(
              themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
            ),
            title: Text(
              'Choose Theme',
              style: TextStyle(
                color: AppTheme.getTextColor(
                  themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
                ),
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<ThemeMode>(
                  title: Text(
                    'Light',
                    style: TextStyle(
                      color: AppTheme.getTextColor(
                        themeProvider.isDarkMode
                            ? Brightness.dark
                            : Brightness.light,
                      ),
                    ),
                  ),
                  value: ThemeMode.light,
                  groupValue: themeProvider.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      themeProvider.setThemeMode(value);
                      Navigator.of(context).pop();
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: Text(
                    'Dark',
                    style: TextStyle(
                      color: AppTheme.getTextColor(
                        themeProvider.isDarkMode
                            ? Brightness.dark
                            : Brightness.light,
                      ),
                    ),
                  ),
                  value: ThemeMode.dark,
                  groupValue: themeProvider.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      themeProvider.setThemeMode(value);
                      Navigator.of(context).pop();
                    }
                  },
                ),
                RadioListTile<ThemeMode>(
                  title: Text(
                    'System',
                    style: TextStyle(
                      color: AppTheme.getTextColor(
                        themeProvider.isDarkMode
                            ? Brightness.dark
                            : Brightness.light,
                      ),
                    ),
                  ),
                  value: ThemeMode.system,
                  groupValue: themeProvider.themeMode,
                  onChanged: (value) {
                    if (value != null) {
                      themeProvider.setThemeMode(value);
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.mediumSpacing),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: AppTheme.primaryColor, size: 24),
                    const SizedBox(width: AppTheme.mediumSpacing),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.getTextColor(
                          themeProvider.isDarkMode
                              ? Brightness.dark
                              : Brightness.light,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.mediumSpacing),
                ...children,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return SwitchListTile(
          title: Text(
            title,
            style: TextStyle(
              color: AppTheme.getTextColor(
                themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
              ),
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: AppTheme.getTextSecondaryColor(
                themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
              ),
            ),
          ),
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.primaryColor,
        );
      },
    );
  }

  Widget _buildListTile({
    required String title,
    required String subtitle,
    required IconData icon,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return ListTile(
          leading: Icon(icon, color: iconColor ?? AppTheme.primaryColor),
          title: Text(
            title,
            style: TextStyle(
              color: AppTheme.getTextColor(
                themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
              ),
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              color: AppTheme.getTextSecondaryColor(
                themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
              ),
            ),
          ),
          onTap: onTap,
          trailing:
              onTap != null
                  ? Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.getTextSecondaryColor(
                      themeProvider.isDarkMode
                          ? Brightness.dark
                          : Brightness.light,
                    ),
                  )
                  : null,
        );
      },
    );
  }
}

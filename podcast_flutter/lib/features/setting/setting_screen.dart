// ================ SCREEN ================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'setting_viewmodel.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  late SettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SettingsViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: const _SettingsScreenContent(),
    );
  }
}

// ================ SCREEN CONTENT ================
class _SettingsScreenContent extends StatelessWidget {
  const _SettingsScreenContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0f172a), // background-dark
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header
                const _SettingsHeader(),

                // Main content with loading state
                Expanded(
                  child: viewModel.isLoading
                      ? const _LoadingState()
                      : const _SettingsList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ================ LOADING STATE ================
class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: Color(0xFF3c83f6)),
    );
  }
}

// ================ SETTINGS HEADER ================
class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader();

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, viewModel, child) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          decoration: BoxDecoration(
            color: const Color(0xFF0f172a).withValues(alpha: 0.8),
            border: Border(
              bottom: BorderSide(
                color: const Color(0xFF334155).withValues(alpha: 0.3),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  color: Color(0xFFF1F5F9),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ================ SETTINGS LIST ================
class _SettingsList extends StatelessWidget {
  const _SettingsList();

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, viewModel, child) {
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            // Account Section
            _SettingsSection(
              title: 'Account',
              settings: viewModel.accountSettings,
              showSubtitle: true,
              showValue: false,
            ),

            const SizedBox(height: 24),

            // Downloads Section
            _SettingsSection(
              title: 'Downloads',
              settings: viewModel.downloadSettings,
              showToggle: true,
            ),

            const SizedBox(height: 24),

            // Support Section
            _SettingsSection(
              title: 'Support',
              settings: viewModel.supportSettings,
            ),

            const SizedBox(height: 32),

            // Logout Button
            _LogoutButton(),

            SizedBox(height: MediaQuery.of(context).padding.bottom + 120),
          ],
        );
      },
    );
  }
}

// ================ SETTINGS SECTION ================
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<SettingOption> settings;
  final bool showSubtitle;
  final bool showValue;
  final bool showToggle;

  const _SettingsSection({
    required this.title,
    required this.settings,
    this.showSubtitle = false,
    this.showValue = false,
    this.showToggle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              color: Color(0xFF94a3b8), // slate-400
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1e293b), // surface-dark
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: settings.asMap().entries.map((entry) {
              final index = entry.key;
              final setting = entry.value;
              return Column(
                children: [
                  _SettingsItem(
                    setting: setting,
                    showSubtitle: showSubtitle,
                    showValue: showValue,
                    showToggle: showToggle,
                  ),
                  if (index < settings.length - 1)
                    const Divider(
                      height: 0,
                      thickness: 0.5,
                      color: Color(0xFF334155), // border-dark
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ================ SETTINGS ITEM ================
class _SettingsItem extends StatelessWidget {
  final SettingOption setting;
  final bool showSubtitle;
  final bool showValue;
  final bool showToggle;

  const _SettingsItem({
    required this.setting,
    this.showSubtitle = false,
    this.showValue = false,
    this.showToggle = false,
  });

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<SettingsViewModel>(context, listen: false);

    if (showToggle) {
      return _buildToggleItem(context, viewModel);
    }

    return InkWell(
      onTap: () => viewModel.navigateToSetting(context, setting),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            // Icon
            Icon(
              setting.icon,
              color: const Color(0xFF3c83f6), // primary
              size: 22,
            ),

            const SizedBox(width: 12),

            // Title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    setting.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  if (showSubtitle && setting.subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        setting.subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF3c83f6),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Value or chevron
            if (showValue && setting.value != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  setting.value!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF94a3b8), // slate-400
                  ),
                ),
              ),

            if (setting.type == SettingType.info)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  setting.value ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF94a3b8),
                  ),
                ),
              )
            else if (setting.type == SettingType.external)
              const Icon(Icons.open_in_new, color: Color(0xFF94a3b8), size: 20)
            else
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF64748b), // slate-500
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleItem(BuildContext context, SettingsViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(setting.icon, color: const Color(0xFF3c83f6), size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              setting.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
          Switch(
            value: setting.isEnabled,
            onChanged: (value) {
              viewModel.toggleSetting(setting.id, value);
            },
            activeThumbColor: const Color(0xFF3c83f6),
            activeTrackColor: const Color(0xFF3c83f6).withValues(alpha: 0.5),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFF334155),
          ),
        ],
      ),
    );
  }
}

// ================ LOGOUT BUTTON ================
class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsViewModel>(
      builder: (context, viewModel, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: InkWell(
            onTap: viewModel.isLoggingOut
                ? null
                : () => viewModel.logout(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
              ),
              child: Center(
                child: viewModel.isLoggingOut
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.red,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Log Out',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

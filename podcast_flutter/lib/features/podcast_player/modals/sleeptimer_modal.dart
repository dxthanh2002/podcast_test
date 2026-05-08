import 'package:flutter/material.dart';

class SleepTimerModal extends StatefulWidget {
  final int initialMinutes;
  final SleepTimerMode initialMode;

  const SleepTimerModal({
    super.key,
    this.initialMinutes = 45,
    this.initialMode = SleepTimerMode.off,
  });

  @override
  State<SleepTimerModal> createState() => _SleepTimerModalState();
}

class _SleepTimerModalState extends State<SleepTimerModal> {
  late SleepTimerMode _selectedMode;
  late int _customMinutes;
  late double _sliderValue;

  final List<SleepTimerOption> _presetOptions = const [
    SleepTimerOption(
      mode: SleepTimerMode.off,
      minutes: 0,
      label: 'Off',
      description: 'None',
    ),
    SleepTimerOption(
      mode: SleepTimerMode.minutes,
      minutes: 15,
      label: '15m',
      description: 'Power Nap',
    ),
    SleepTimerOption(
      mode: SleepTimerMode.minutes,
      minutes: 30,
      label: '30m',
      description: 'Focus',
    ),
    SleepTimerOption(
      mode: SleepTimerMode.endOfEpisode,
      minutes: 0,
      label: 'End',
      description: 'Episode',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.initialMode;
    _customMinutes = widget.initialMinutes;
    _sliderValue = widget.initialMinutes.toDouble().clamp(1, 120);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 24),
            width: 40,
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Row(
              children: [
                Text(
                  'Sleep Timer',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: _presetOptions.length,
              itemBuilder: (context, index) {
                final option = _presetOptions[index];
                return _TimerPresetCard(
                  option: option,
                  isSelected: _isOptionSelected(option),
                  onTap: () => _selectPreset(option),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'CUSTOM DURATION',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$_customMinutes',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF60A5FA),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'min',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF60A5FA),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 8,
                    activeTrackColor: const Color(0xFF60A5FA),
                    inactiveTrackColor: const Color(0xFF334155),
                    thumbColor: const Color(0xFF60A5FA),
                    overlayColor: const Color(0x2060A5FA),
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 14,
                      elevation: 0,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 24,
                    ),
                  ),
                  child: Slider(
                    value: _sliderValue,
                    min: 1,
                    max: 120,
                    divisions: 119,
                    onChanged: (value) {
                      setState(() {
                        _sliderValue = value;
                        _customMinutes = value.round();
                        _selectedMode = SleepTimerMode.minutes;
                      });
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        '1 min',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      Text(
                        '120 min',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
            child: ElevatedButton(
              onPressed: _onDonePressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF1F5F9),
                foregroundColor: const Color(0xFF0F172A),
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                elevation: 8,
                shadowColor: Colors.black.withValues(alpha: 0.2),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isOptionSelected(SleepTimerOption option) {
    if (option.mode == SleepTimerMode.off) {
      return _selectedMode == SleepTimerMode.off;
    }
    if (option.mode == SleepTimerMode.endOfEpisode) {
      return _selectedMode == SleepTimerMode.endOfEpisode;
    }
    return _selectedMode == SleepTimerMode.minutes &&
        _customMinutes == option.minutes;
  }

  void _selectPreset(SleepTimerOption option) {
    setState(() {
      _selectedMode = option.mode;
      if (option.mode == SleepTimerMode.minutes) {
        _customMinutes = option.minutes;
        _sliderValue = option.minutes.toDouble();
      }
    });
  }

  void _onDonePressed() {
    Navigator.pop(
      context,
      SleepTimerSettings(mode: _selectedMode, minutes: _customMinutes),
    );
  }
}

class _TimerPresetCard extends StatelessWidget {
  final SleepTimerOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimerPresetCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF60A5FA).withValues(alpha: 0.15)
              : const Color(0x801E293B),
          borderRadius: BorderRadius.circular(28),
          border: isSelected
              ? Border.all(color: const Color(0xFF60A5FA), width: 2)
              : Border.all(color: Colors.transparent, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              option.label,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isSelected ? const Color(0xFF60A5FA) : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              option.description,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum SleepTimerMode { off, minutes, endOfEpisode }

class SleepTimerOption {
  final SleepTimerMode mode;
  final int minutes;
  final String label;
  final String description;

  const SleepTimerOption({
    required this.mode,
    required this.minutes,
    required this.label,
    required this.description,
  });
}

class SleepTimerSettings {
  final SleepTimerMode mode;
  final int minutes;

  const SleepTimerSettings({required this.mode, required this.minutes});

  bool get isActive => mode != SleepTimerMode.off;

  int get totalSeconds => minutes * 60;

  String get displayText {
    switch (mode) {
      case SleepTimerMode.off:
        return 'OFF';
      case SleepTimerMode.minutes:
        return '$minutes MIN';
      case SleepTimerMode.endOfEpisode:
        return 'END';
    }
  }
}

extension SleepTimerModalExtension on BuildContext {
  Future<SleepTimerSettings?> showSleepTimerModal({
    SleepTimerSettings? initialSettings,
  }) {
    final settings =
        initialSettings ??
        const SleepTimerSettings(mode: SleepTimerMode.off, minutes: 45);

    return showModalBottomSheet<SleepTimerSettings>(
      context: this,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SleepTimerModal(
          initialMinutes: settings.minutes,
          initialMode: settings.mode,
        );
      },
    );
  }
}

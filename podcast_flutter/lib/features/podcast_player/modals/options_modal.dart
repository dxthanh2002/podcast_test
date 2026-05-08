import 'package:flutter/material.dart';
import '../player_viewmodel.dart';
import '../../../services/queue_service.dart';
import '../../../widgets/success_check_popup.dart';

class OptionsModal extends StatelessWidget {
  final Episode episode;

  const OptionsModal({
    super.key,
    required this.episode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 24),
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFF334155),
              borderRadius: BorderRadius.circular(3),
            ),
          ),

          // Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 28),
            child: Row(
              children: [
                Text(
                  'Options',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Options List
          _OptionTile(
            icon: Icons.queue_music_rounded,
            title: 'Add to Queue',
            subtitle: 'Play this episode next',
            onTap: () {
              final queueEpisode = QueueEpisode(
                id: episode.id,
                title: episode.title,
                podcastName: episode.podcastName,
                artworkUrl: episode.artworkUrl,
                audioUrl: episode.audioUrl,
                durationSeconds: episode.durationSeconds,
              );
              QueueService.instance.addToQueue(queueEpisode);
              
              Navigator.pop(context);

              // Show success checking popup
              SuccessCheckPopup.show(context);
            },
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: const Color(0xFFCBD5E1),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension OptionsModalExtension on BuildContext {
  Future<void> showOptionsModal({required Episode episode}) {
    return showModalBottomSheet(
      context: this,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return OptionsModal(episode: episode);
      },
    );
  }
}

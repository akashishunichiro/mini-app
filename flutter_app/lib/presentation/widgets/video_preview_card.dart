import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yt_downloader/core/constants/app_constants.dart';
import 'package:yt_downloader/core/localization/app_localizations.dart';
import 'package:yt_downloader/data/models/video_info_model.dart';

class VideoPreviewCard extends StatelessWidget {
  final VideoInfoModel videoInfo;
  final String selectedQuality;
  final void Function(String) onQualityChanged;
  final VoidCallback onDownloadPressed;

  const VideoPreviewCard({
    super.key,
    required this.videoInfo,
    required this.selectedQuality,
    required this.onQualityChanged,
    required this.onDownloadPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildThumbnail(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  videoInfo.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                _buildMetaRow(
                  Icons.person_outline,
                  videoInfo.channel,
                  theme,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetaRow(
                        Icons.timer_outlined,
                        videoInfo.formattedDuration,
                        theme,
                      ),
                    ),
                    if (videoInfo.formattedViews.isNotEmpty)
                      Expanded(
                        child: _buildMetaRow(
                          Icons.visibility_outlined,
                          videoInfo.formattedViews,
                          theme,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l.selectQuality,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _buildQualitySelector(context),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: onDownloadPressed,
                  icon: const Icon(Icons.download_rounded),
                  label: Text('${l.download} ($selectedQuality)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnail() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: videoInfo.thumbnail,
              fit: BoxFit.cover,
              placeholder: (_, __) => Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(color: Colors.grey),
              ),
              errorWidget: (_, __, ___) => Container(
                color: Colors.grey.shade800,
                child: const Icon(Icons.image_not_supported, color: Colors.white54),
              ),
            ),
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  videoInfo.formattedDuration,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaRow(IconData icon, String text, ThemeData theme) {
    return Row(
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildQualitySelector(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppConstants.qualities.map((q) {
        final isSelected = q == selectedQuality;
        return ChoiceChip(
          label: Text(q.toUpperCase()),
          selected: isSelected,
          onSelected: (_) => onQualityChanged(q),
          selectedColor: Colors.red,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : null,
            fontWeight: FontWeight.w600,
          ),
          avatar: q == 'mp3'
              ? Icon(Icons.music_note, size: 16, color: isSelected ? Colors.white : null)
              : null,
        );
      }).toList(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:yt_downloader/core/localization/app_localizations.dart';
import 'package:yt_downloader/presentation/providers/download_provider.dart';
import 'package:yt_downloader/presentation/screens/history_screen.dart';
import 'package:yt_downloader/presentation/screens/settings_screen.dart';
import 'package:yt_downloader/presentation/widgets/video_preview_card.dart';
import 'package:yt_downloader/presentation/widgets/download_progress_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _urlController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _urlController.text = data!.text!;
    }
  }

  void _onDownloadPressed(BuildContext context) {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    final provider = context.read<DownloadProvider>();
    if (provider.state == DownloadState.ready ||
        provider.state == DownloadState.done) {
      provider.startDownload().then((path) {
        if (path != null && context.mounted) {
          _showSnackBar(
            context,
            AppLocalizations.of(context).downloadComplete,
            isSuccess: true,
          );
        }
      });
    } else {
      provider.fetchVideoInfo(url);
    }
  }

  void _showSnackBar(BuildContext context, String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isSuccess ? Colors.green : Colors.red,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.play_arrow, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            Text(l.appName, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Consumer<DownloadProvider>(
        builder: (context, provider, _) {
          if (provider.state == DownloadState.error) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showSnackBar(context, provider.errorMessage);
              provider.reset();
            });
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                _buildHeroSection(context, l, theme),
                const SizedBox(height: 24),
                _buildInputSection(context, l, provider),
                const SizedBox(height: 20),
                if (provider.state == DownloadState.fetchingInfo)
                  _buildFetchingCard(l, theme),
                if (provider.state == DownloadState.ready ||
                    provider.state == DownloadState.done)
                  VideoPreviewCard(
                    videoInfo: provider.videoInfo!,
                    selectedQuality: provider.selectedQuality,
                    onQualityChanged: provider.setQuality,
                    onDownloadPressed: () => _onDownloadPressed(context),
                  ),
                if (provider.state == DownloadState.downloading)
                  DownloadProgressWidget(
                    progress: provider.downloadProgress,
                    downloadedBytes: provider.downloadedBytes,
                    totalBytes: provider.totalBytes,
                    onCancel: () {
                      provider.cancelDownload();
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, AppLocalizations l, ThemeData theme) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF0000), Color(0xFFCC0000)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: const Icon(Icons.download_rounded, color: Colors.white, size: 40),
        ),
        const SizedBox(height: 16),
        Text(
          l.appName,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildInputSection(
      BuildContext context, AppLocalizations l, DownloadProvider provider) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: l.pasteLinkHint,
              prefixIcon: const Icon(Icons.link),
              suffixIcon: IconButton(
                icon: const Icon(Icons.content_paste_rounded),
                onPressed: _pasteFromClipboard,
                tooltip: 'Paste',
              ),
            ),
            onChanged: (_) {
              if (provider.state != DownloadState.idle) {
                provider.reset();
              }
            },
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: provider.state == DownloadState.fetchingInfo ||
                    provider.state == DownloadState.downloading
                ? null
                : () => _onDownloadPressed(context),
            icon: Icon(
              provider.state == DownloadState.ready
                  ? Icons.download_rounded
                  : Icons.search,
            ),
            label: Text(
              provider.state == DownloadState.ready ||
                      provider.state == DownloadState.done
                  ? l.download
                  : l.fetchingInfo.split('...').first,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFetchingCard(AppLocalizations l, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircularProgressIndicator(color: Colors.red),
            const SizedBox(height: 16),
            Text(l.fetchingInfo, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

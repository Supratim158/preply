import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import '../../../services/github_service.dart';
import '../../../theme/app_colors.dart';
import 'github_insights_dialog.dart';

class GitHubConnectCard extends StatefulWidget {
  final VoidCallback? onStatusChanged;

  const GitHubConnectCard({
    super.key,
    this.onStatusChanged,
  });

  @override
  State<GitHubConnectCard> createState() => _GitHubConnectCardState();
}

class _GitHubConnectCardState extends State<GitHubConnectCard> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  bool _loading = true;
  bool _connected = false;
  bool _actionInProgress = false;

  String? _username;
  String? _avatarUrl;
  DateTime? _lastSyncedAt;
  DateTime? _connectedAt;
  int _repositoryCount = 0;

  static const Color _accentColor = Color(0xFF6366F1); // Indigo profile accent

  @override
  void initState() {
    super.initState();
    _appLinks = AppLinks();
    _initDeepLinks();
    _fetchStatus();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  void _initDeepLinks() {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        if (uri.scheme == 'preply' && uri.host == 'github') {
          _handleDeepLink(uri);
        }
      },
      onError: (err) {
        debugPrint('AppLinks stream error: $err');
      },
    );

    _appLinks.getInitialLink().then((uri) {
      if (uri != null && uri.scheme == 'preply' && uri.host == 'github') {
        _handleDeepLink(uri);
      }
    }).catchError((err) {
      debugPrint('AppLinks initial link error: $err');
    });
  }

  Future<void> _handleDeepLink(Uri uri) async {
    await _fetchStatus();

    if (!mounted) return;

    if (_connected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GitHub connected successfully! 🎉'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } else {
      final msg = uri.queryParameters['message'] ?? 'Connection was not completed.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('GitHub connection failed: $msg'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _fetchStatus() async {
    setState(() => _loading = true);
    try {
      final data = await GitHubService.getGithubStatus();
      if (!mounted) return;

      final isConn = data['connected'] == true;
      DateTime? synced;
      if (data['lastSyncedAt'] != null) {
        synced = DateTime.tryParse(data['lastSyncedAt'].toString())?.toLocal();
      }
      DateTime? connAt;
      if (data['connectedAt'] != null) {
        connAt = DateTime.tryParse(data['connectedAt'].toString())?.toLocal();
      }

      setState(() {
        _connected = isConn;
        _username = data['username']?.toString();
        _avatarUrl = data['avatarUrl']?.toString();
        _lastSyncedAt = synced;
        _connectedAt = connAt;
        _repositoryCount = (data['repositoryCount'] as num?)?.toInt() ?? 0;
        _loading = false;
      });

      widget.onStatusChanged?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _connected = false;
        _loading = false;
      });
    }
  }

  Future<void> _handleConnect() async {
    setState(() => _actionInProgress = true);
    try {
      await GitHubService.connectGithub();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to open GitHub OAuth: ${e.toString().replaceFirst('Exception: ', '')}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _actionInProgress = false);
      }
    }
  }

  Future<void> _handleSync() async {
    setState(() => _actionInProgress = true);
    try {
      final res = await GitHubService.syncGithubRepositories();
      await _fetchStatus();

      if (!mounted) return;
      final total = res['totalSynced'] ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully synchronized $total repositories! ✨'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sync failed: ${e.toString().replaceFirst('Exception: ', '')}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _actionInProgress = false);
      }
    }
  }

  Future<void> _handleDisconnect() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: dialogCtx.sheetBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: dialogCtx.sheetBorder),
        ),
        title: Text(
          'Disconnect GitHub?',
          style: TextStyle(
            color: dialogCtx.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to disconnect your GitHub account? All cached repository data and career insights will be safely removed.',
          style: TextStyle(
            color: dialogCtx.textSecondary,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: dialogCtx.textMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _actionInProgress = true);
    try {
      await GitHubService.disconnectGithub();
      await _fetchStatus();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('GitHub account disconnected successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Disconnect failed: ${e.toString().replaceFirst('Exception: ', '')}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _actionInProgress = false);
      }
    }
  }

  void _openCareerInsights() {
    GitHubInsightsSheet.show(context);
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E293B).withOpacity(0.50)
            : const Color(0xFFE2E8F0).withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : const Color(0xFFCBD5E1),
          width: 0.9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header matching ProfileCard sections
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _accentColor.withOpacity(0.22),
                      _accentColor.withOpacity(0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: _accentColor.withOpacity(0.25),
                    width: 0.8,
                  ),
                ),
                child: const Icon(
                  Icons.code_rounded,
                  color: _accentColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'GitHub Sync',
                style: TextStyle(
                  color: context.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _connected
                      ? const Color(0xFF10B981).withOpacity(0.12)
                      : (isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06)),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _connected
                        ? const Color(0xFF10B981).withOpacity(0.3)
                        : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1)),
                    width: 0.7,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 3,
                      backgroundColor: _connected
                          ? const Color(0xFF10B981)
                          : context.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _connected ? 'Connected' : 'Not Connected',
                      style: TextStyle(
                        color: _connected
                            ? const Color(0xFF10B981)
                            : context.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (!_connected)
            _buildDisconnectedContent(context)
          else
            _buildConnectedContent(context),
        ],
      ),
    );
  }

  Widget _buildDisconnectedContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Connect your GitHub account to synchronize repositories, inspect activity, and discover your strongest technical domain.',
          style: TextStyle(
            color: context.textSecondary,
            fontSize: 12.5,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _actionInProgress ? null : _handleConnect,
            icon: _actionInProgress
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.link_rounded, size: 18),
            label: Text(_actionInProgress ? 'Connecting...' : 'Connect GitHub'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF24292F),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectedContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User identity row
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: _accentColor.withOpacity(0.18),
              backgroundImage: (_avatarUrl != null && _avatarUrl!.isNotEmpty)
                  ? NetworkImage(_avatarUrl!)
                  : null,
              child: (_avatarUrl == null || _avatarUrl!.isEmpty)
                  ? const Icon(Icons.person_rounded, color: _accentColor, size: 20)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _username ?? 'GitHub User',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _lastSyncedAt != null
                        ? 'Last synced: ${_formatDate(_lastSyncedAt!)}'
                        : (_connectedAt != null
                            ? 'Connected on ${_formatDate(_connectedAt!)}'
                            : 'Not yet synchronized'),
                    style: TextStyle(
                      color: context.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Repository count badge
        if (_repositoryCount > 0)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _accentColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _accentColor.withOpacity(0.20),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 15,
                  color: _accentColor,
                ),
                const SizedBox(width: 8),
                Text(
                  '$_repositoryCount accessible repositories cached',
                  style: const TextStyle(
                    fontSize: 12,
                    color: _accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

        // Action Buttons: Sync Repos & Career Insights
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _actionInProgress ? null : _handleSync,
                icon: _actionInProgress
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded, size: 16),
                label: const Text('Sync Repos'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _accentColor,
                  side: BorderSide(color: _accentColor.withOpacity(0.45)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _openCareerInsights,
                icon: const Icon(Icons.insights_rounded, size: 16),
                label: const Text('Career Insights'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 6),

        // Disconnect text button
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _actionInProgress ? null : _handleDisconnect,
            icon: const Icon(
              Icons.link_off_rounded,
              size: 14,
              color: Color(0xFFEF4444),
            ),
            label: const Text(
              'Disconnect GitHub',
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
      ],
    );
  }
}

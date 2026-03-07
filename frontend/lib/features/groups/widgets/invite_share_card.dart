import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'package:overcast/core/theme.dart';

class InviteShareCard extends StatelessWidget {
  final String inviteCode;
  final String groupName;

  const InviteShareCard({
    super.key,
    required this.inviteCode,
    required this.groupName,
  });

  void _copyCode(BuildContext context) {
    Clipboard.setData(ClipboardData(text: inviteCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Invite code copied'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareCode() {
    Share.share(
      'Join my OverCast group "$groupName"! '
      'Use invite code: $inviteCode',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invite Code',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      inviteCode,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                            color: AppTheme.primaryGreen,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _copyCode(context),
                  icon: const Icon(Icons.copy),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.surfaceGreen,
                    foregroundColor: AppTheme.primaryGreen,
                  ),
                  tooltip: 'Copy code',
                ),
                const SizedBox(width: 4),
                IconButton.filled(
                  onPressed: _shareCode,
                  icon: const Icon(Icons.share),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  tooltip: 'Share invite',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

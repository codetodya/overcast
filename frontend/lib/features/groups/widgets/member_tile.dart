import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:overcast/core/theme.dart';
import 'package:overcast/features/groups/models/member_model.dart';

class MemberTile extends StatelessWidget {
  final MemberModel member;
  final bool isCurrentUserHost;
  final bool isCurrentUser;
  final VoidCallback? onRemove;

  const MemberTile({
    super.key,
    required this.member,
    this.isCurrentUserHost = false,
    this.isCurrentUser = false,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isHost = member.role == 'host';

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppTheme.surfaceGreen,
        backgroundImage: member.avatarUrl != null
            ? CachedNetworkImageProvider(member.avatarUrl!)
            : null,
        child: member.avatarUrl == null
            ? Text(
                member.displayName.isNotEmpty
                    ? member.displayName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
      title: Row(
        children: [
          Flexible(
            child: Text(
              member.displayName,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isCurrentUser) ...[
            const SizedBox(width: 6),
            Text(
              '(You)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[500],
                  ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        'Joined ${_formatDate(member.joinedAt)}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isHost)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Host',
                style: TextStyle(
                  color: AppTheme.primaryGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (isCurrentUserHost && !isHost && !isCurrentUser)
            IconButton(
              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
              tooltip: 'Remove member',
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

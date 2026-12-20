import 'package:flutter/material.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

class WorkspaceCard extends StatelessWidget {
  const WorkspaceCard({
    super.key,
    required this.workspace,
    required this.onTap,
    this.onTeamTap,
     this.onDelete,
  });

  final WorkspaceEntity workspace;
  final VoidCallback onTap;
  final VoidCallback? onTeamTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFDBEAFE),
          child: Text(
            workspace.name.isNotEmpty ? workspace.name[0].toUpperCase() : '?',
            style: const TextStyle(
              color: Color(0xFF1D4ED8),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          workspace.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('${workspace.memberIds.length} members'),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Delete Workspace',
              ),
            IconButton(
              tooltip: 'Team Members',
              onPressed: onTeamTap,
              icon: const Icon(Icons.people_outline),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}

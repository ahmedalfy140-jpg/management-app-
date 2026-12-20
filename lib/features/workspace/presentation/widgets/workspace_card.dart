import 'package:flutter/material.dart';
import 'package:project_management_app/features/workspace/domain/entities/workspace_entity.dart';

class WorkspaceCard extends StatelessWidget {
  const WorkspaceCard({
    super.key,
    required this.workspace,
    required this.onTap,
    this.onTeamTap,
    this.onDelete,
    this.isDeleting = false,
  });

  final WorkspaceEntity workspace;
  final VoidCallback onTap;
  final VoidCallback? onTeamTap;
  final VoidCallback? onDelete;
  final bool isDeleting;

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
              isDeleting
                  ? Padding(
                      padding: const EdgeInsets.all(20),

                      child: SizedBox(
                          width: 48,
                            height: 48,
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5,),
                          ),
                        ),
                      ),
                    )
                  : IconButton(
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

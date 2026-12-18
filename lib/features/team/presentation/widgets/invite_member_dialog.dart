
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:project_management_app/features/team/presentation/manager/cubit/team_cubit.dart';
import 'package:project_management_app/features/team/presentation/manager/cubit/team_state.dart';

class InviteMemberDialog extends StatefulWidget {
  const InviteMemberDialog({
    super.key,
    required this.workspaceId,
    required this.invitedBy,
  });

  final String workspaceId;
  final String invitedBy;

  @override
  State<InviteMemberDialog> createState() => _InviteMemberDialogState();
}

class _InviteMemberDialogState extends State<InviteMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parentContext = context;

    return BlocConsumer<TeamCubit, TeamState>(
      listener: (context, state) {
        if (state is InvitationSent) {
          Navigator.pop(context);

          ScaffoldMessenger.of(parentContext).showSnackBar(
            const SnackBar(
              content: Text('Invitation sent successfully!'),
            ),
          );
        }

        if (state is TeamFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is TeamOperationLoading;

        return AlertDialog(
          title: const Text('Invite Team Member'),
          content: Form(
            key: _formKey,
            child: TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email address',
                hintText: 'example@email.com',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Please enter an email address';
                }

                if (!RegExp(
                  r'^[^@]+@[^@]+\.[^@]+$',
                ).hasMatch(email)) {
                  return 'Please enter a valid email address';
                }

                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading
                  ? null
                  : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () {
                      if (!_formKey.currentState!.validate()) {
                        return;
                      }

                      context.read<TeamCubit>().sendInvitation(
                            workspaceId: widget.workspaceId,
                            email: _emailController.text.trim(),
                            invitedBy: widget.invitedBy,
                          );
                    },
              child: isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Send Invitation'),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/chat/models/chat_message.dart';
import 'package:dairy_frontend/features/staff_management/providers/staff_provider.dart';

enum StaffFlowStep {
  initial,
  inviteEmail,
  inviteFirst,
  inviteLast,
  inviteRole,
  inviteConfirm,
  viewList,
  manageRoles,
  createRoleName,
  createRoleDesc,
  done,
}

class StaffConversationFlow {
  StaffFlowStep _step = StaffFlowStep.initial;
  String? _email;
  String? _firstName;
  String? _lastName;
  String? _roleId;
  String? _roleName;
  String? _newRoleName;
  String? _newRoleDesc;
  String? _organizationId;

  static const _staffActions = [
    ActionChoice(
      id: 'invite',
      label: 'Invite Staff',
      subtitle: 'Add a new team member by email',
      icon: Icons.person_add_alt_1_rounded,
      color: Color(0xFF2563EB),
    ),
    ActionChoice(
      id: 'view',
      label: 'View All Staff',
      subtitle: 'See your team and their status',
      icon: Icons.people_rounded,
      color: Color(0xFF0D9488),
    ),
    ActionChoice(
      id: 'roles',
      label: 'Manage Roles',
      subtitle: 'Create and assign roles',
      icon: Icons.shield_rounded,
      color: Color(0xFF7C3AED),
    ),
  ];

  void reset({String? organizationId}) {
    _step = StaffFlowStep.initial;
    _email = null;
    _firstName = null;
    _lastName = null;
    _roleId = null;
    _roleName = null;
    _newRoleName = null;
    _newRoleDesc = null;
    _organizationId = organizationId;
  }

  StaffFlowStep get currentStep => _step;

  ChatMessage getInitialMessage() {
    _step = StaffFlowStep.initial;
    return ChatMessage.actionChoices(
      text: 'Here\'s what I can help you with in Staff Management. Tap an option and I\'ll walk you through it step by step.',
      choices: List.from(_staffActions),
      flowId: 'staff',
    );
  }

  ChatMessage? handleActionTap(String actionId) {
    switch (actionId) {
      case 'invite':
        _step = StaffFlowStep.inviteEmail;
        _email = null;
        _firstName = null;
        _lastName = null;
        _roleId = null;
        _roleName = null;
        return ChatMessage.formField(
          prompt: 'Let\'s invite someone! What\'s their email address?',
          fieldKey: 'email',
          hintText: 'e.g. john@company.com',
          flowId: 'staff',
        );
      case 'view':
        _step = StaffFlowStep.viewList;
        return ChatMessage.loading('Loading staff list...', flowId: 'staff');
      case 'roles':
        _step = StaffFlowStep.manageRoles;
        return ChatMessage.loading('Loading roles...', flowId: 'staff');
      case '__confirm__':
        _step = StaffFlowStep.done;
        return ChatMessage.loading('Sending invitation...', flowId: 'staff');
      case '__cancel__':
        _step = StaffFlowStep.done;
        return ChatMessage.text('Cancelled! Tap "Staff" to start again whenever you\'re ready.', flowId: 'staff');
      case '__create_role__':
        _step = StaffFlowStep.createRoleName;
        return ChatMessage.formField(
          prompt: 'What should the new role be called?',
          fieldKey: 'roleName',
          hintText: 'e.g. Store Manager',
          flowId: 'staff',
        );
      default:
        if (_step == StaffFlowStep.inviteRole) {
          _roleId = actionId;
          return _buildConfirmMessage();
        }
        return null;
    }
  }

  ChatMessage? handleTextInput(String text) {
    switch (_step) {
      case StaffFlowStep.inviteEmail:
        if (!_isValidEmail(text)) {
          return ChatMessage.text(
            'Hmm, that doesn\'t look like a valid email. Could you double-check and try again?',
            flowId: 'staff',
          );
        }
        _email = text.trim().toLowerCase();
        _step = StaffFlowStep.inviteFirst;
        return ChatMessage.formField(
          prompt: 'Great! What\'s their first name? (optional)',
          fieldKey: 'firstName',
          hintText: 'e.g. John',
          isOptional: true,
          flowId: 'staff',
        );

      case StaffFlowStep.inviteFirst:
        _firstName = text.trim();
        _step = StaffFlowStep.inviteLast;
        return ChatMessage.formField(
          prompt: 'Last name? (optional)',
          fieldKey: 'lastName',
          hintText: 'e.g. Doe',
          isOptional: true,
          flowId: 'staff',
        );

      case StaffFlowStep.inviteLast:
        _lastName = text.trim();
        _step = StaffFlowStep.inviteRole;
        return null;

      case StaffFlowStep.createRoleName:
        if (text.trim().isEmpty) {
          return ChatMessage.text('Role name can\'t be empty. What should it be called?', flowId: 'staff');
        }
        _newRoleName = text.trim();
        _step = StaffFlowStep.createRoleDesc;
        return ChatMessage.formField(
          prompt: 'Give it a short description:',
          fieldKey: 'roleDesc',
          hintText: 'e.g. Can manage products and view reports',
          flowId: 'staff',
        );

      case StaffFlowStep.createRoleDesc:
        _newRoleDesc = text.trim();
        _step = StaffFlowStep.done;
        return ChatMessage.loading('Creating role...', flowId: 'staff');

      default:
        return null;
    }
  }

  Future<ChatMessage?> executeAction(StaffProvider provider) async {
    switch (_step) {
      case StaffFlowStep.viewList:
        try {
          await provider.loadStaff(organizationId: _organizationId);
          final staff = provider.staffList;
          if (staff.isEmpty) {
            _step = StaffFlowStep.done;
            return ChatMessage.result(
              isSuccess: true,
              title: 'No Staff Yet',
              message: 'Tap "Invite Staff" to add your first team member!',
              flowId: 'staff',
            );
          }
          final details = staff.map((s) {
            final status = s.status == 'active' ? 'Active' : s.status == 'pending' ? 'Pending' : 'Inactive';
            return '${s.fullName.isNotEmpty ? s.fullName : s.email}  ·  $status';
          }).toList();
          _step = StaffFlowStep.done;
          return ChatMessage.result(
            isSuccess: true,
            title: 'Staff (${staff.length})',
            message: 'Here\'s your team:',
            details: details,
            flowId: 'staff',
          );
        } catch (e) {
          _step = StaffFlowStep.done;
          return ChatMessage.result(
            isSuccess: false,
            title: 'Couldn\'t Load Staff',
            message: 'Something went wrong: $e',
            flowId: 'staff',
          );
        }

      case StaffFlowStep.manageRoles:
        try {
          await provider.loadRoles(organizationId: _organizationId);
          final roles = provider.roleList;
          final choices = roles.map((r) => ActionChoice(
            id: r.id,
            label: r.name,
            subtitle: r.description.isNotEmpty ? r.description : '',
            icon: Icons.shield_rounded,
            color: const Color(0xFF7C3AED),
          )).toList();
          choices.add(const ActionChoice(
            id: '__create_role__',
            label: 'Create New Role',
            subtitle: 'Add a custom role',
            icon: Icons.add_circle_rounded,
            color: Color(0xFF0D9488),
          ));
          return ChatMessage.actionChoices(
            text: roles.isEmpty
                ? 'No roles yet. Create one?'
                : 'Pick a role or create a new one:',
            choices: choices,
            flowId: 'staff',
          );
        } catch (e) {
          _step = StaffFlowStep.done;
          return ChatMessage.result(
            isSuccess: false,
            title: 'Couldn\'t Load Roles',
            message: 'Something went wrong: $e',
            flowId: 'staff',
          );
        }

      case StaffFlowStep.inviteRole:
        final roles = provider.roleList;
        if (roles.isEmpty) {
          try {
            await provider.loadRoles(organizationId: _organizationId);
          } catch (_) {}
        }
        final updatedRoles = provider.roleList;
        if (updatedRoles.isEmpty) {
          return ChatMessage.formField(
            prompt: 'No roles exist yet. Type a role name to create one on the fly (e.g. "Manager"):',
            fieldKey: 'roleName',
            hintText: 'e.g. Manager',
            flowId: 'staff',
          );
        }
        final choices = updatedRoles.map((r) => ActionChoice(
          id: r.id,
          label: r.name,
          subtitle: r.description.isNotEmpty ? r.description : '',
          icon: Icons.shield_rounded,
          color: const Color(0xFF7C3AED),
        )).toList();
        choices.add(const ActionChoice(
          id: '__create_role__',
          label: 'Create New Role',
          subtitle: 'For this invitation',
          icon: Icons.add_circle_rounded,
          color: Color(0xFF0D9488),
        ));
        return ChatMessage.actionChoices(
          text: 'Pick a role for ${_firstName ?? _email}:',
          choices: choices,
          flowId: 'staff',
        );

      case StaffFlowStep.done:
        if (_email != null) {
          try {
            final err = await provider.inviteStaff(
              email: _email!,
              firstName: _firstName ?? '',
              lastName: _lastName ?? '',
              roleIds: _roleId != null ? [_roleId!] : [],
              organizationId: _organizationId,
            );
            if (err != null) {
              return ChatMessage.result(
                isSuccess: false,
                title: 'Invite Failed',
                message: err,
                flowId: 'staff',
              );
            }
            await provider.loadStaff(organizationId: _organizationId);
            final name = [_firstName, _lastName].where((n) => n != null && n.isNotEmpty).join(' ');
            return ChatMessage.result(
              isSuccess: true,
              title: 'Invitation Sent!',
              message: 'Invited ${name.isNotEmpty ? name : _email}.',
              details: [
                'Email: $_email',
                if (name.isNotEmpty) 'Name: $name',
                if (_roleName != null) 'Role: $_roleName',
                'They\'ll receive an email to set up their account.',
              ],
              flowId: 'staff',
            );
          } catch (e) {
            return ChatMessage.result(
              isSuccess: false,
              title: 'Invite Failed',
              message: 'Something went wrong: $e',
              flowId: 'staff',
            );
          }
        }
        if (_newRoleName != null) {
          try {
            final roleCode = _newRoleName!.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
            final err = await provider.createRole(roleCode, _newRoleName!, _newRoleDesc ?? '');
            if (err != null) {
              return ChatMessage.result(
                isSuccess: false,
                title: 'Couldn\'t Create Role',
                message: err,
                flowId: 'staff',
              );
            }
            await provider.loadRoles(organizationId: _organizationId);
            return ChatMessage.result(
              isSuccess: true,
              title: 'Role Created!',
              message: '$_newRoleName has been added.',
              flowId: 'staff',
            );
          } catch (e) {
            return ChatMessage.result(
              isSuccess: false,
              title: 'Couldn\'t Create Role',
              message: 'Something went wrong: $e',
              flowId: 'staff',
            );
          }
        }
        return null;

      default:
        return null;
    }
  }

  void confirmRoleSelection(String roleId, String roleName) {
    _roleId = roleId;
    _roleName = roleName;
  }

  ChatMessage _buildConfirmMessage() {
    final name = [_firstName, _lastName].where((n) => n != null && n.isNotEmpty).join(' ');
    return ChatMessage.actionChoices(
      text: 'Here\'s the summary:\n\n'
          'Email: $_email\n'
          'Name: ${name.isNotEmpty ? name : "(not set)"}\n'
          'Role: ${_roleName ?? "(not set)"}\n\n'
          'Shall I send the invitation?',
      choices: [
        const ActionChoice(
          id: '__confirm__',
          label: 'Yes, Send Invite',
          subtitle: 'Send the invitation now',
          icon: Icons.check_circle_rounded,
          color: Color(0xFF0D9488),
        ),
        const ActionChoice(
          id: '__cancel__',
          label: 'Cancel',
          subtitle: 'Start over',
          icon: Icons.cancel_rounded,
          color: Color(0xFFDC2626),
        ),
      ],
      flowId: 'staff',
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email.trim());
  }
}

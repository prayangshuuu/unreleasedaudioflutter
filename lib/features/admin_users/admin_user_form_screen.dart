import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'admin_user_models.dart';
import 'admin_user_repository.dart';

/// Create/edit form for platform users. Backend roles are just `admin` and
/// `user` (see `database/seeders/RoleSeeder.php`) — no "staff"/other roles
/// exist server-side, so the dropdown only offers those two plus "none".
class AdminUserFormScreen extends ConsumerStatefulWidget {
  final AdminUser? existing;

  const AdminUserFormScreen({super.key, this.existing});

  bool get isEdit => existing != null;

  @override
  ConsumerState<AdminUserFormScreen> createState() => _AdminUserFormScreenState();
}

class _AdminUserFormScreenState extends ConsumerState<AdminUserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  final _newLabelNameController = TextEditingController();
  String? _role;
  bool _emailVerified = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _emailController = TextEditingController(text: existing?.email ?? '');
    _role = existing != null ? (existing.roles.isNotEmpty ? existing.roles.first : null) : 'user';
    _emailVerified = existing?.emailVerified ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _newLabelNameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      if (widget.isEdit) {
        await ref.read(adminUserRepositoryProvider).update(
              widget.existing!.id,
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
              role: _role,
              emailVerified: _emailVerified,
            );
      } else {
        await ref.read(adminUserRepositoryProvider).create(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
              role: _role,
              emailVerified: _emailVerified,
              newLabelName: _newLabelNameController.text,
            );
      }
      if (mounted) {
        showAppSnackBar(context, widget.isEdit ? 'User updated.' : 'User created.');
        context.pop();
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: Text(widget.isEdit ? 'Edit user' : 'New user')),
      body: AbsorbPointer(
        absorbing: _saving,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              SizedBox(height: tokens.spaceMd),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Email is required' : null,
              ),
              SizedBox(height: tokens.spaceMd),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: widget.isEdit ? 'New password (leave blank to keep)' : 'Password',
                ),
                validator: (v) {
                  if (widget.isEdit) return null;
                  return (v == null || v.length < 8) ? 'Minimum 8 characters' : null;
                },
              ),
              SizedBox(height: tokens.spaceMd),
              DropdownButtonFormField<String?>(
                initialValue: _role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('None')),
                  DropdownMenuItem(value: 'user', child: Text('User')),
                  DropdownMenuItem(value: 'admin', child: Text('Admin')),
                ],
                onChanged: (v) => setState(() => _role = v),
              ),
              if (!widget.isEdit && _role == 'user') ...[
                SizedBox(height: tokens.spaceMd),
                TextFormField(
                  controller: _newLabelNameController,
                  decoration: const InputDecoration(
                    labelText: 'New label name',
                    helperText: 'The "user" role requires a label — this creates one and makes them its owner.',
                  ),
                ),
              ],
              SizedBox(height: tokens.spaceSm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Email verified'),
                value: _emailVerified,
                onChanged: (v) => setState(() => _emailVerified = v),
              ),
              SizedBox(height: tokens.spaceLg),
              UAButton.primary(
                label: widget.isEdit ? 'Save changes' : 'Create user',
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

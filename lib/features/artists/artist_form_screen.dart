import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_exception.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/theme/ua_tokens.dart';
import '../../core/widgets/widgets.dart';
import 'artist_model.dart';
import 'artist_repository.dart';

/// Create/edit form for a full artist record. Pass [artist] to edit an
/// existing one; omit it to create a new one.
///
/// Fields are intentionally scoped to what a mobile user actually fills in —
/// name, stage name, type, bio, and the handful of social/streaming IDs the
/// API echoes back via `social_links`. `country_id` is skipped: it has no
/// lookup endpoint within this app's Artists/Labels/Video Releases scope, so
/// there's nothing sensible to bind a picker to. YouTube/VEVO channel fields
/// and the legacy `label_ids` assignment are left for a dedicated
/// admin-catalog screen outside this scope.
class ArtistFormScreen extends ConsumerStatefulWidget {
  final ArtistModel? artist;

  const ArtistFormScreen({super.key, this.artist});

  @override
  ConsumerState<ArtistFormScreen> createState() => _ArtistFormScreenState();
}

class _ArtistFormScreenState extends ConsumerState<ArtistFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _stageName;
  late final TextEditingController _bio;
  late final TextEditingController _spotify;
  late final TextEditingController _appleMusic;
  late final TextEditingController _x;
  late final TextEditingController _website;
  late final TextEditingController _facebook;
  late final TextEditingController _tiktok;
  late final TextEditingController _ownerIdOverride;
  String _artistType = 'solo';
  bool _featuredOnLanding = false;
  bool _saving = false;

  bool get _isEditing => widget.artist != null;

  @override
  void initState() {
    super.initState();
    final a = widget.artist;
    _name = TextEditingController(text: a?.name ?? '');
    _stageName = TextEditingController(text: a?.stageName ?? '');
    _bio = TextEditingController(text: a?.bio ?? '');
    _spotify = TextEditingController(text: a?.socialLinks.spotify != null ? _extractId(a!.socialLinks.spotify!) : '');
    _appleMusic = TextEditingController();
    _x = TextEditingController(text: a?.socialLinks.x != null ? _extractHandle(a!.socialLinks.x!) : '');
    _website = TextEditingController();
    _facebook = TextEditingController();
    _tiktok = TextEditingController();
    _ownerIdOverride = TextEditingController();
    _artistType = a?.artistType ?? 'solo';
  }

  /// The API only ever returns full URLs for social links, so when editing
  /// we can't perfectly recover the raw stored ID/handle — best-effort strip.
  String _extractId(String url) => url.split('/').last;

  String _extractHandle(String url) => url.split('/').last;

  @override
  void dispose() {
    _name.dispose();
    _stageName.dispose();
    _bio.dispose();
    _spotify.dispose();
    _appleMusic.dispose();
    _x.dispose();
    _website.dispose();
    _facebook.dispose();
    _tiktok.dispose();
    _ownerIdOverride.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final user = ref.read(authProviderUserOrThrow);
    final fields = <String, dynamic>{
      'name': _name.text.trim(),
      'stage_name': _stageName.text.trim(),
      'artist_type': _artistType,
      'bio': _bio.text.trim().isEmpty ? null : _bio.text.trim(),
      'spotify_id': _spotify.text.trim().isEmpty ? null : _spotify.text.trim(),
      'apple_music_id': _appleMusic.text.trim().isEmpty ? null : _appleMusic.text.trim(),
      'x_handle': _x.text.trim().isEmpty ? null : _x.text.trim(),
      'website_url': _website.text.trim().isEmpty ? null : _website.text.trim(),
      'facebook_url': _facebook.text.trim().isEmpty ? null : _facebook.text.trim(),
      'tiktok_username': _tiktok.text.trim().isEmpty ? null : _tiktok.text.trim(),
    };

    // owner_id is required by the API unless the caller can implicitly
    // self-own; sending our own id always satisfies that, and admins may
    // override it to assign the artist to a different user.
    final override = int.tryParse(_ownerIdOverride.text.trim());
    fields['owner_id'] = (user.isAdmin && override != null) ? override : user.id;
    if (user.isAdmin) {
      fields['featured_on_landing'] = _featuredOnLanding;
    }

    try {
      if (_isEditing) {
        await ref.read(artistRepositoryProvider).update(widget.artist!.id, fields);
      } else {
        await ref.read(artistRepositoryProvider).create(fields);
      }
      if (mounted) {
        showAppSnackBar(context, _isEditing ? 'Artist updated.' : 'Artist created.');
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (e) {
      if (mounted) showAppSnackBar(context, e.fieldError('name') ?? e.message, isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(authProviderUserOrThrow).isAdmin;
    final tokens = context.ua;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit artist' : 'New artist')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: tokens.screenHorizontal, vertical: tokens.spaceBase),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Artist name is required.' : null,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(controller: _stageName, decoration: const InputDecoration(labelText: 'Stage name')),
            SizedBox(height: tokens.spaceMd),
            DropdownButtonFormField<String>(
              initialValue: _artistType,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: 'solo', child: Text('Solo artist')),
                DropdownMenuItem(value: 'band', child: Text('Band')),
              ],
              onChanged: (v) => setState(() => _artistType = v ?? 'solo'),
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _bio,
              decoration: const InputDecoration(labelText: 'Bio'),
              maxLines: 4,
              maxLength: 5000,
            ),
            SizedBox(height: tokens.spaceSm),
            Text('Social & streaming', style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: tokens.spaceSm),
            TextFormField(controller: _spotify, decoration: const InputDecoration(labelText: 'Spotify artist ID')),
            SizedBox(height: tokens.spaceMd),
            TextFormField(controller: _appleMusic, decoration: const InputDecoration(labelText: 'Apple Music artist ID')),
            SizedBox(height: tokens.spaceMd),
            TextFormField(controller: _x, decoration: const InputDecoration(labelText: 'X (Twitter) handle')),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _website,
              decoration: const InputDecoration(labelText: 'Website URL'),
              keyboardType: TextInputType.url,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _facebook,
              decoration: const InputDecoration(labelText: 'Facebook URL'),
              keyboardType: TextInputType.url,
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(controller: _tiktok, decoration: const InputDecoration(labelText: 'TikTok username')),
            if (isAdmin) ...[
              SizedBox(height: tokens.spaceLg),
              Text('Admin', style: Theme.of(context).textTheme.titleMedium),
              SizedBox(height: tokens.spaceSm),
              TextFormField(
                controller: _ownerIdOverride,
                decoration: const InputDecoration(
                  labelText: 'Assign to user ID (optional)',
                  helperText: 'Leave blank to own this artist yourself.',
                ),
                keyboardType: TextInputType.number,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Featured on landing page'),
                value: _featuredOnLanding,
                onChanged: (v) => setState(() => _featuredOnLanding = v),
              ),
            ],
            SizedBox(height: tokens.spaceLg),
            UAButton.primary(label: _isEditing ? 'Save changes' : 'Create artist', isLoading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

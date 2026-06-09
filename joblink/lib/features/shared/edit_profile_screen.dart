import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';
import '../widgets/user_avatar.dart';
import 'location_map_widget.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, this.photoRequired = false});

  final bool photoRequired;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _district = TextEditingController();
  final _sector = TextEditingController();
  final _picker = ImagePicker();

  bool _loading = false;
  bool _uploadingPhoto = false;
  bool _initialized = false;
  bool _locationInitialized = false;
  String? _error;
  double _latitude = AppConfig.defaultLat;
  double _longitude = AppConfig.defaultLon;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initLocationFromDevice());
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _district.dispose();
    _sector.dispose();
    super.dispose();
  }

  void _initFromUser() {
    if (_initialized) return;
    final user = ref.read(authProvider).user;
    if (user == null) return;
    _name.text = user.fullName;
    _phone.text = user.phoneNumber;
    _district.text = user.district ?? '';
    _sector.text = user.sector ?? '';
    _latitude = user.latitude ?? AppConfig.defaultLat;
    _longitude = user.longitude ?? AppConfig.defaultLon;
    _initialized = true;
  }

  Future<void> _initLocationFromDevice() async {
    if (_locationInitialized) return;
    final user = ref.read(authProvider).user;
    if (user?.latitude != null && user?.longitude != null) {
      _locationInitialized = true;
      return;
    }
    final loc = await ref.read(locationServiceProvider).getLocationOrDefault();
    if (mounted) {
      setState(() {
        _latitude = loc.lat;
        _longitude = loc.lon;
        _locationInitialized = true;
      });
    }
  }

  void _goHome() {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    context.go(user.isWorker ? '/worker/home' : '/client/home');
  }

  Future<void> _pickAndUploadPhoto() async {
    final l10n = AppLocalizations.of(context);
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (picked == null) return;

      setState(() {
        _uploadingPhoto = true;
        _error = null;
      });

      final bytes = await picked.readAsBytes();
      final filename = picked.name.trim().isNotEmpty
          ? picked.name
          : 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await ref.read(uploadServiceProvider).uploadProfilePhoto(
            bytes: bytes,
            filename: filename,
          );
      await ref.read(authProvider.notifier).refreshProfile();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.photoUploaded)),
        );
        if (widget.photoRequired &&
            ref.read(authProvider).user?.hasProfilePhoto == true) {
          _goHome();
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;

    final user = ref.read(authProvider).user;
    if (user != null && !user.hasProfilePhoto) {
      setState(() => _error = l10n.profilePhotoRequiredError);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).updateProfile({
        'full_name': _name.text.trim(),
        'phone_number': _phone.text.trim(),
        'district': _district.text.trim(),
        'sector': _sector.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
      });
      await ref.read(authProvider.notifier).refreshProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileUpdated)),
        );
        if (widget.photoRequired) {
          _goHome();
        } else {
          context.pop();
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _initFromUser();
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authProvider).user;
    final hasPhoto = user?.hasProfilePhoto ?? false;

    return PopScope(
      canPop: !widget.photoRequired,
      child: Scaffold(
        appBar: AppPageHeader(
          title: widget.photoRequired
              ? l10n.profilePhotoRequiredTitle
              : l10n.editProfile,
          leading: widget.photoRequired
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => context.pop(),
                ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: AuthFormCard(
              child: Column(
                children: [
                  if (widget.photoRequired) ...[
                    Text(
                      l10n.profilePhotoRequiredBody,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      UserAvatar(
                        name: user?.fullName ?? '',
                        photoUrl: user?.profilePhoto,
                        radius: 48,
                        fontSize: 36,
                      ),
                      if (_uploadingPhoto)
                        const Positioned.fill(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      Material(
                        color: AppColors.primary,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: _uploadingPhoto ? null : _pickAndUploadPhoto,
                          customBorder: const CircleBorder(),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.profilePhotoHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: hasPhoto
                              ? AppColors.textSecondary
                              : AppColors.error,
                          fontWeight:
                              hasPhoto ? FontWeight.normal : FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    controller: _name,
                    label: l10n.fullName,
                    icon: Icons.person_outline_rounded,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? l10n.fullName : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _phone,
                    label: l10n.phone,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        v == null || v.trim().length < 10 ? l10n.phone : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _district,
                    label: l10n.district,
                    icon: Icons.place_outlined,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _sector,
                    label: l10n.sector,
                    icon: Icons.map_outlined,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LocationMapSection(
                    latitude: _latitude,
                    longitude: _longitude,
                    locationService: ref.read(locationServiceProvider),
                    onLocationChanged: (lat, lon) {
                      setState(() {
                        _latitude = lat;
                        _longitude = lon;
                      });
                    },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    ErrorBanner(message: _error!),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: widget.photoRequired && !hasPhoto
                        ? l10n.profilePhotoRequiredTitle
                        : l10n.save,
                    loading: _loading,
                    onPressed: hasPhoto || !widget.photoRequired
                        ? _save
                        : _pickAndUploadPhoto,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

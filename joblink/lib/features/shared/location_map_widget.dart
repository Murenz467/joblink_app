import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../services/location_service.dart';
import '../widgets/app_components.dart';

/// Interactive map for picking or viewing a location (OpenStreetMap — no API key).
class LocationMapWidget extends StatefulWidget {
  const LocationMapWidget({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.onLocationChanged,
    this.height = 220,
    this.interactive = true,
    this.locationService,
    this.expand = false,
  });

  final double latitude;
  final double longitude;
  final void Function(double lat, double lon) onLocationChanged;
  final double height;
  final bool interactive;
  final LocationService? locationService;
  final bool expand;

  @override
  State<LocationMapWidget> createState() => _LocationMapWidgetState();
}

class _LocationMapWidgetState extends State<LocationMapWidget> {
  late final MapController _mapController;
  late LatLng _center;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _center = LatLng(widget.latitude, widget.longitude);
  }

  @override
  void didUpdateWidget(LocationMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude) {
      _center = LatLng(widget.latitude, widget.longitude);
      _mapController.move(_center, _mapController.camera.zoom);
    }
  }

  void _onMapMoved() {
    final center = _mapController.camera.center;
    setState(() => _center = center);
    widget.onLocationChanged(center.latitude, center.longitude);
  }

  Future<void> _goToCurrentLocation() async {
    if (!widget.interactive) return;
    setState(() => _locating = true);
    try {
      final service = widget.locationService ?? LocationService();
      final pos = await service.getCurrentPosition();
      if (pos != null && mounted) {
        final target = LatLng(pos.latitude, pos.longitude);
        _mapController.move(target, 15);
        setState(() => _center = target);
        widget.onLocationChanged(target.latitude, target.longitude);
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final mapStack = Stack(
      children: [
        FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 14,
                minZoom: 5,
                maxZoom: 18,
                interactionOptions: InteractionOptions(
                  flags: widget.interactive
                      ? InteractiveFlag.all
                      : InteractiveFlag.none,
                ),
                onPositionChanged: (position, hasGesture) {
                  if (hasGesture) _onMapMoved();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.joblink.rw',
                ),
              ],
            ),
            if (widget.interactive)
              IgnorePointer(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
                        size: 42,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '${_center.latitude.toStringAsFixed(5)}, ${_center.longitude.toStringAsFixed(5)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                ),
              ),
            ),
            if (widget.interactive)
              Positioned(
                right: AppSpacing.sm,
                top: AppSpacing.sm,
                child: Material(
                  color: AppColors.surface,
                  elevation: 2,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: InkWell(
                    onTap: _locating ? null : _goToCurrentLocation,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: _locating
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Tooltip(
                              message: l10n.useMyLocation,
                              child: const Icon(
                                Icons.my_location_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
          ],
        );

    final clipped = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: widget.expand
          ? mapStack
          : SizedBox(height: widget.height, child: mapStack),
    );
    return clipped;
  }
}

/// Full-screen map picker — returns selected coordinates or null if cancelled.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({
    super.key,
    this.initialLat,
    this.initialLon,
    this.title,
  });

  final double? initialLat;
  final double? initialLon;
  final String? title;

  static Future<({double lat, double lon})?> open(
    BuildContext context, {
    double? initialLat,
    double? initialLon,
    String? title,
  }) {
    return Navigator.of(context).push<({double lat, double lon})>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLat: initialLat,
          initialLon: initialLon,
          title: title,
        ),
      ),
    );
  }

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late double _lat;
  late double _lon;

  @override
  void initState() {
    super.initState();
    _lat = widget.initialLat ?? AppConfig.defaultLat;
    _lon = widget.initialLon ?? AppConfig.defaultLon;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? l10n.yourLocation),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Text(
              l10n.dragMapToAdjust,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: LocationMapWidget(
                latitude: _lat,
                longitude: _lon,
                expand: true,
                onLocationChanged: (lat, lon) {
                  setState(() {
                    _lat = lat;
                    _lon = lon;
                  });
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: PrimaryButton(
              label: l10n.confirmLocation,
              onPressed: () => Navigator.pop(context, (lat: _lat, lon: _lon)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Map section with label and optional full-screen expand.
class LocationMapSection extends StatelessWidget {
  const LocationMapSection({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.onLocationChanged,
    this.locationService,
    this.title,
  });

  final double latitude;
  final double longitude;
  final void Function(double lat, double lon) onLocationChanged;
  final LocationService? locationService;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title ?? l10n.yourLocation,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                final result = await LocationPickerScreen.open(
                  context,
                  initialLat: latitude,
                  initialLon: longitude,
                  title: l10n.yourLocation,
                );
                if (result != null) {
                  onLocationChanged(result.lat, result.lon);
                }
              },
              icon: const Icon(Icons.fullscreen_rounded, size: 18),
              label: Text(l10n.openFullMap),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.dragMapToAdjust,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        LocationMapWidget(
          latitude: latitude,
          longitude: longitude,
          locationService: locationService,
          onLocationChanged: onLocationChanged,
        ),
      ],
    );
  }
}

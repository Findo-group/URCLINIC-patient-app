import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/location_issue_text.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/datasources/location_source.dart';
import '../../../data/models/map_branch.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../cubit/map_cubit.dart';
import '../widgets/map_branch_card.dart';
import '../widgets/map_location.dart';
import '../widgets/map_pin.dart';
import '../widgets/map_top_bar.dart';

/// C3 map: the published branches as pins on a real map. Tapping a pin shows
/// its card; the card opens the clinic page or Google Maps.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => MapCubit(
        c.read<ClinicRepository>(),
        lang: context.languageCode,
        location: c.read<LocationSource>(),
      ),
      child: const _MapView(),
    );
  }
}

class _MapView extends StatefulWidget {
  const _MapView();

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  final _controller = MapController();

  /// Kuwait City, shown until the branches are known.
  static const _kuwait = LatLng(29.3759, 47.9774);

  static LatLng _point(MapBranch b) => LatLng(b.latitude!, b.longitude!);

  /// Shows every pin once the branches arrive.
  void _fitAll(List<MapBranch> branches) {
    if (branches.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.fitCamera(
        CameraFit.coordinates(
          coordinates: [for (final b in branches) _point(b)],
          padding: const EdgeInsets.fromLTRB(48, 140, 48, 180),
          maxZoom: 14,
        ),
      );
    });
  }

  /// Brings [point] to the middle of the map, zoomed in enough.
  void _moveTo(LatLng point) {
    final zoom = _controller.camera.zoom;
    _controller.move(point, zoom < 13 ? 13 : zoom);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MapCubit>();
    return Scaffold(
      backgroundColor: AppColors.mapLand,
      body: MultiBlocListener(
        listeners: [
          BlocListener<MapCubit, MapState>(
            listenWhen: (a, b) => a.located != b.located,
            listener: (context, s) =>
                _moveTo(LatLng(s.me!.latitude, s.me!.longitude)),
          ),
          BlocListener<MapCubit, MapState>(
            listenWhen: (a, b) => a.locationFailures != b.locationFailures,
            listener: (context, s) =>
                showAppToast(context, s.locationIssue!.text(context.l10n)),
          ),
        ],
        child: BlocConsumer<MapCubit, MapState>(
          listenWhen: (a, b) =>
              a.status != b.status ||
              (b.selected != null && a.selected != b.selected),
          listener: (context, s) {
            if (s.status == MapStatus.ready && s.selected == null) {
              _fitAll(s.branches);
            } else if (s.selected != null) {
              _moveTo(_point(s.selected!));
            }
          },
          builder: (context, s) {
            if (s.status == MapStatus.failure) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: Column(
                    spacing: AppSpacing.s24,
                    children: [
                      const MapTopBar(),
                      AppErrorView(offline: s.offline, onRetry: cubit.load),
                    ],
                  ),
                ),
              );
            }
            return Stack(
              children: [
                FlutterMap(
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: _kuwait,
                    initialZoom: 10,
                    minZoom: 5,
                    maxZoom: 18,
                    onTap: (_, _) => cubit.clearSelection(),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.urclinic.patient',
                    ),
                    MarkerLayer(
                      markers: [
                        for (final b in s.branches)
                          Marker(
                            point: _point(b),
                            width: MapPin.box,
                            height: MapPin.box,
                            alignment: Alignment.topCenter,
                            child: MapPin(
                              label: b.label,
                              selected: b == s.selected,
                              onTap: () => cubit.select(b),
                            ),
                          ),
                        if (s.me != null)
                          Marker(
                            point: LatLng(s.me!.latitude, s.me!.longitude),
                            width: MapMeDot.size,
                            height: MapMeDot.size,
                            child: const MapMeDot(),
                          ),
                      ],
                    ),
                    // The map tiles come from OpenStreetMap, which asks for this.
                    SimpleAttributionLayer.singleLink(
                      text: 'OpenStreetMap contributors',
                      // The corner the "موقعي" button leaves free.
                      alignment: Directionality.of(context) == TextDirection.rtl
                          ? Alignment.bottomLeft
                          : Alignment.bottomRight,
                    ),
                  ],
                ),
                SafeArea(
                  child: Stack(
                    children: [
                      const PositionedDirectional(
                        top: AppSpacing.s16,
                        start: AppSpacing.s16,
                        end: AppSpacing.s16,
                        child: MapTopBar(),
                      ),
                      if (s.status == MapStatus.loading)
                        const Center(child: CircularProgressIndicator()),
                      if (s.status == MapStatus.ready && s.branches.isEmpty)
                        PositionedDirectional(
                          top: 84,
                          start: AppSpacing.s16,
                          end: AppSpacing.s16,
                          child: _EmptyNote(context.l10n.mapEmptyNote),
                        ),
                      // The button sits above the card of the tapped pin.
                      PositionedDirectional(
                        start: AppSpacing.s16,
                        end: AppSpacing.s16,
                        bottom: AppSpacing.s24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          spacing: AppSpacing.s12,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: MapLocateButton(
                                busy: s.locating,
                                onTap: cubit.locate,
                              ),
                            ),
                            if (s.selected != null)
                              MapBranchCard(
                                branch: s.selected!,
                                onTap: () => context.push(
                                  '${AppRoutes.clinic}?id=${s.selected!.id}',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// `.mapnote`: why the map has no pins.
class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s14),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      boxShadow: AppShadows.float,
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppText.body.copyWith(color: AppColors.muted),
    ),
  );
}

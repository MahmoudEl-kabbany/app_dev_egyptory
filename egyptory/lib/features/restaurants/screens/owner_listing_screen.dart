import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/restaurant_repository.dart';
import '../widgets/owner_header.dart';

class OwnerListingScreen extends StatefulWidget {
  const OwnerListingScreen({super.key});

  @override
  State<OwnerListingScreen> createState() => _OwnerListingScreenState();
}

class _OwnerListingScreenState extends State<OwnerListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameEn = TextEditingController();
  final _nameAr = TextEditingController();
  final _cuisine = TextEditingController();
  final _phone = TextEditingController();
  final _descriptionEn = TextEditingController();
  final _descriptionAr = TextEditingController();
  final _visitDuration = TextEditingController(text: '75');
  final _mapController = MapController();

  String? _selectedId;
  String? _editingId;
  Restaurant? _lastSaved;
  String? _placeId;
  String? _cityId;
  GeoPoint? _location;
  Map<String, List<OpenWindow>> _hours = {};
  Set<String> _tags = {};
  bool _outdoor = false;
  bool _familyFriendly = false;
  bool _saving = false;
  bool _editing = false;

  static const _tagLabels = {
    'street-food': 'Street food',
    'nile': 'Nile views',
    'ancient-history': 'Ancient history',
    'sunsets': 'Sunsets',
    'hidden-gems': 'Hidden gems',
    'local-favourite': 'Local favourite',
    'islamic-history': 'Islamic history',
  };

  @override
  void dispose() {
    _nameEn.dispose();
    _nameAr.dispose();
    _cuisine.dispose();
    _phone.dispose();
    _descriptionEn.dispose();
    _descriptionAr.dispose();
    _visitDuration.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _load(Restaurant? restaurant, String id) {
    _editingId = id;
    _placeId = restaurant?.placeId;
    _nameEn.text = restaurant?.nameEn ?? '';
    _nameAr.text = restaurant?.nameAr ?? '';
    _cuisine.text = restaurant?.cuisine ?? '';
    _phone.text = restaurant?.phone ?? '';
    _descriptionEn.text = restaurant?.descriptionEn ?? '';
    _descriptionAr.text = restaurant?.descriptionAr ?? '';
    _visitDuration.text = '${restaurant?.avgVisitMin ?? 75}';
    _cityId = restaurant?.cityId;
    _location = restaurant?.location;
    _hours = {
      for (final entry
          in restaurant?.openingHours.week.entries ??
              const <MapEntry<String, List<OpenWindow>>>[])
        entry.key: List.of(entry.value),
    };
    _tags = restaurant?.tags.toSet() ?? {};
    _outdoor = restaurant?.outdoor ?? false;
    _familyFriendly = restaurant?.familyFriendly ?? false;
  }

  void _newListing(List<City> cities) {
    final id = context.read<Db>().restaurants.doc().id;
    setState(() {
      _load(null, id);
      _cityId = cities.firstOrNull?.id;
      _editing = true;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final uid = context.read<SessionState>().uid;
    final id = _editingId;
    if (uid == null || id == null) return;
    final visitDuration = int.tryParse(_visitDuration.text.trim());
    final candidate = Restaurant(
      id: id,
      ownerId: uid,
      placeId: _placeId ?? 'restaurant-$id',
      cityId: _cityId ?? '',
      name: _nameEn.text.trim(),
      nameEn: _nameEn.text.trim(),
      nameAr: _nameAr.text.trim(),
      cuisine: _nullable(_cuisine.text),
      phone: _nullable(_phone.text),
      location: _location,
      openingHours: OpeningHours(Map.of(_hours)),
      avgVisitMin: visitDuration ?? 0,
      tags: _tags.toList()..sort(),
      outdoor: _outdoor,
      familyFriendly: _familyFriendly,
      descriptionEn: _nullable(_descriptionEn.text),
      descriptionAr: _nullable(_descriptionAr.text),
    );
    final invalid = validateRestaurantListing(candidate);
    if (invalid != null) {
      if (invalid == 'location') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.owner_listingLocationRequired)),
        );
      } else if (invalid == 'hours') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.owner_listingHoursRequired)),
        );
      }
      return;
    }
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<RestaurantRepository>().save(candidate);
      if (!mounted) return;
      setState(() {
        _lastSaved = candidate;
        _selectedId = candidate.id;
        _editing = false;
      });
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.owner_listingSaved)),
      );
    } catch (error) {
      if (mounted) showErrorSnackBar(messenger, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static String? _nullable(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  Future<GeoPoint?> _pickLocation(List<City> cities) async {
    final city = cities.where((item) => item.id == _cityId).firstOrNull;
    if (city == null) return null;
    final initial = _location == null
        ? LatLng(city.center.latitude, city.center.longitude)
        : LatLng(_location!.latitude, _location!.longitude);
    return showModalBottomSheet<GeoPoint>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _LocationPicker(
        cityName: city.nameEn,
        initial: initial,
        controller: _mapController,
      ),
    );
  }

  Future<void> _pickTime(String day, int index, bool opening) async {
    final window = _hours[day]![index];
    final current = opening ? window.open : window.close;
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (selected == null) return;
    final minute = selected.hour * 60 + selected.minute;
    setState(() {
      final windows = List<OpenWindow>.of(_hours[day]!);
      windows[index] = opening
          ? OpenWindow(minute, window.close)
          : OpenWindow(window.open, minute);
      _hours[day] = windows;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: StreamBuilder<List<City>>(
        stream: context.read<PlacesRepository>().watchCities(),
        builder: (context, citySnapshot) {
          if (citySnapshot.hasError) {
            return ErrorView(error: citySnapshot.error);
          }
          if (!citySnapshot.hasData) return const LoadingView();
          final cities = citySnapshot.data!;
          final ownerUid = context.watch<SessionState>().uid ?? '';
          return StreamBuilder<List<Restaurant>>(
            stream: context.read<RestaurantRepository>().watchOwnedBy(ownerUid),
            builder: (context, snapshot) {
              if (snapshot.hasError) return ErrorView(error: snapshot.error);
              if (!snapshot.hasData) return const LoadingView();
              final restaurants = snapshot.data!;
              final selected =
                  restaurants
                      .where((item) => item.id == _selectedId)
                      .firstOrNull ??
                  (_lastSaved?.id == _selectedId ? _lastSaved : null) ??
                  restaurants.firstOrNull;
              return Column(
                children: [
                  OwnerHeader(title: context.l10n.nav_listing),
                  Expanded(
                    child: !_editing
                        ? _overview(cities, restaurants, selected)
                        : Form(
                            key: _formKey,
                            child: ListView(
                              padding: const EdgeInsets.all(AppSpacing.screen),
                              children: [
                                SectionTitle(
                                  context.l10n.owner_listingIdentity,
                                ),
                                LabeledTextField(
                                  key: const ValueKey('owner-name-en'),
                                  label: context.l10n.owner_listingNameEn,
                                  controller: _nameEn,
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty
                                      ? context.l10n.owner_listingNameRequired
                                      : null,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                LabeledTextField(
                                  key: const ValueKey('owner-name-ar'),
                                  label: context.l10n.owner_listingNameAr,
                                  controller: _nameAr,
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty
                                      ? context.l10n.owner_listingNameRequired
                                      : null,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                LabeledTextField(
                                  label: context.l10n.owner_listingCuisine,
                                  controller: _cuisine,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                LabeledTextField(
                                  label: context.l10n.owner_listingPhone,
                                  controller: _phone,
                                  keyboardType: TextInputType.phone,
                                ),
                                SectionTitle(
                                  context.l10n.owner_listingLocation,
                                ),
                                DropdownButtonFormField<String>(
                                  key: ValueKey(_cityId),
                                  initialValue:
                                      cities.any((city) => city.id == _cityId)
                                      ? _cityId
                                      : null,
                                  decoration: InputDecoration(
                                    labelText: context.l10n.owner_listingCity,
                                  ),
                                  items: [
                                    for (final city in cities)
                                      DropdownMenuItem(
                                        value: city.id,
                                        child: Text(city.nameEn),
                                      ),
                                  ],
                                  onChanged: (id) => setState(() {
                                    _cityId = id;
                                    _location = null;
                                  }),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                AppButton(
                                  _location == null
                                      ? context.l10n.owner_listingChooseLocation
                                      : '${_location!.latitude.toStringAsFixed(5)}, ${_location!.longitude.toStringAsFixed(5)}',
                                  key: const ValueKey('owner-location-picker'),
                                  onPressed: () async {
                                    final point = await _pickLocation(cities);
                                    if (point != null && mounted) {
                                      setState(() => _location = point);
                                    }
                                  },
                                  icon: Icons.place_outlined,
                                  size: AppButtonSize.medium,
                                  variant: AppButtonVariant.outline,
                                ),
                                SectionTitle(context.l10n.owner_listingHours),
                                for (final day in OpeningHours.days)
                                  _hoursRow(day),
                                SectionTitle(
                                  context.l10n.owner_listingPlannerDetails,
                                ),
                                LabeledTextField(
                                  key: const ValueKey('owner-visit-duration'),
                                  label:
                                      context.l10n.owner_listingVisitDuration,
                                  controller: _visitDuration,
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    final minutes = int.tryParse(
                                      value?.trim() ?? '',
                                    );
                                    return minutes == null || minutes <= 0
                                        ? context
                                              .l10n
                                              .owner_listingVisitDuration
                                        : null;
                                  },
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    context.l10n.owner_listingOutdoor,
                                  ),
                                  value: _outdoor,
                                  onChanged: (value) =>
                                      setState(() => _outdoor = value),
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    context.l10n.owner_listingFamilyFriendly,
                                  ),
                                  value: _familyFriendly,
                                  onChanged: (value) =>
                                      setState(() => _familyFriendly = value),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.sm,
                                  ),
                                  child: Text(
                                    context.l10n.owner_listingTags,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                ),
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    for (final entry in _tagLabels.entries)
                                      TagChip(
                                        label: entry.value,
                                        selected: _tags.contains(entry.key),
                                        onTap: () => setState(() {
                                          if (!_tags.add(entry.key)) {
                                            _tags.remove(entry.key);
                                          }
                                        }),
                                      ),
                                  ],
                                ),
                                SectionTitle(
                                  context.l10n.owner_listingDescriptionEn,
                                ),
                                LabeledTextField(
                                  label:
                                      context.l10n.owner_listingDescriptionEn,
                                  controller: _descriptionEn,
                                  maxLines: 3,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                LabeledTextField(
                                  label:
                                      context.l10n.owner_listingDescriptionAr,
                                  controller: _descriptionAr,
                                  maxLines: 3,
                                ),
                                const SizedBox(height: AppSpacing.xl),
                              ],
                            ),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    ),
    bottomNavigationBar: !_editing
        ? null
        : SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() => _editing = false),
                    child: Text(context.l10n.common_cancel),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      context.l10n.common_save,
                      onPressed: _saving ? null : _save,
                      loading: _saving,
                    ),
                  ),
                ],
              ),
            ),
          ),
  );

  Widget _overview(
    List<City> cities,
    List<Restaurant> restaurants,
    Restaurant? selected,
  ) {
    final l10n = context.l10n;
    if (selected == null) {
      return EmptyState(
        message: l10n.owner_listingNoRestaurants,
        icon: Icons.storefront_outlined,
        action: AppButton(
          l10n.owner_listingCreate,
          onPressed: () => _newListing(cities),
          size: AppButtonSize.medium,
          expand: false,
        ),
      );
    }
    final cityName = cities
        .where((city) => city.id == selected.cityId)
        .firstOrNull
        ?.nameEn;
    final selectedIsSaved = restaurants.any((item) => item.id == selected.id);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        if (restaurants.length > 1)
          DropdownButtonFormField<String>(
            key: ValueKey(selected.id),
            initialValue: selectedIsSaved ? selected.id : null,
            decoration: InputDecoration(labelText: l10n.owner_listingSelect),
            items: [
              for (final restaurant in restaurants)
                DropdownMenuItem(
                  value: restaurant.id,
                  child: Text(restaurant.nameEn),
                ),
            ],
            onChanged: (id) => setState(() => _selectedId = id),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => _newListing(cities),
            icon: const Icon(Icons.add),
            label: Text(l10n.owner_listingCreate),
          ),
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(selected.nameEn),
              ArabicText(selected.nameAr),
              if (cityName != null || selected.cuisine != null)
                Text([?cityName, ?selected.cuisine].join(' · ')),
              if (selected.phone case final phone?) Text(phone),
              if (selected.descriptionEn case final description?)
                Text(description),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          l10n.owner_listingEdit,
          icon: Icons.edit_outlined,
          onPressed: () => setState(() {
            _load(selected, selected.id);
            _editing = true;
          }),
        ),
      ],
    );
  }

  Widget _hoursRow(String day) {
    final windows = _hours[day] ?? const <OpenWindow>[];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              day.toUpperCase(),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          if (windows.isEmpty)
            Expanded(
              child: Text(
                context.l10n.owner_listingClosed,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            Expanded(
              child: Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (var index = 0; index < windows.length; index++)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () => _pickTime(day, index, true),
                          child: Text(_formatMinute(windows[index].open)),
                        ),
                        Text(context.l10n.owner_listingClose),
                        TextButton(
                          onPressed: () => _pickTime(day, index, false),
                          child: Text(_formatMinute(windows[index].close)),
                        ),
                        IconButton(
                          tooltip: context.l10n.common_cancel,
                          onPressed: () => setState(() {
                            final updated = List<OpenWindow>.of(windows)
                              ..removeAt(index);
                            _hours[day] = updated;
                          }),
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          IconButton(
            tooltip: context.l10n.owner_listingOpen,
            onPressed: () => setState(() {
              _hours[day] = [...windows, const OpenWindow(600, 1200)];
            }),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }

  static String _formatMinute(int minute) =>
      '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
}

class _LocationPicker extends StatefulWidget {
  const _LocationPicker({
    required this.cityName,
    required this.initial,
    required this.controller,
  });

  final String cityName;
  final LatLng initial;
  final MapController controller;

  @override
  State<_LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<_LocationPicker> {
  Offset _pinPosition = const Offset(0.5, 0.5);
  GeoPoint? _selectedLocation;

  @override
  void initState() {
    super.initState();
    _selectedLocation = GeoPoint(
      widget.initial.latitude,
      widget.initial.longitude,
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.9,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.cityName,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              final pinOffset = Offset(
                _pinPosition.dx * size.width,
                _pinPosition.dy * size.height,
              );
              return Stack(
                children: [
                  FlutterMap(
                    mapController: widget.controller,
                    options: MapOptions(
                      initialCenter: widget.initial,
                      initialZoom: 14,
                      onPositionChanged: (camera, _) {
                        final selected = camera.screenOffsetToLatLng(pinOffset);
                        _selectedLocation = GeoPoint(
                          selected.latitude,
                          selected.longitude,
                        );
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.egyptory.app',
                      ),
                    ],
                  ),
                  Positioned(
                    left: pinOffset.dx - 24,
                    top: pinOffset.dy - 48,
                    child: GestureDetector(
                      key: const ValueKey('owner-location-pin'),
                      onPanUpdate: (details) {
                        final next = Offset(
                          (pinOffset.dx + details.delta.dx).clamp(
                            24,
                            size.width - 24,
                          ),
                          (pinOffset.dy + details.delta.dy).clamp(
                            24,
                            size.height - 24,
                          ),
                        );
                        final selected = widget.controller.camera
                            .screenOffsetToLatLng(next);
                        setState(() {
                          _pinPosition = Offset(
                            next.dx / size.width,
                            next.dy / size.height,
                          );
                          _selectedLocation = GeoPoint(
                            selected.latitude,
                            selected.longitude,
                          );
                        });
                      },
                      child: Semantics(
                        label: context.l10n.owner_listingDragPin,
                        child: const Icon(
                          Icons.location_pin,
                          size: 48,
                          color: AppColors.nileNavy,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: AppButton(
            context.l10n.owner_listingConfirmLocation,
            onPressed: () {
              if (_selectedLocation != null) {
                Navigator.pop(context, _selectedLocation);
              }
            },
          ),
        ),
      ],
    ),
  );
}

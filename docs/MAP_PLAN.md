# خطة ربط الخريطة (C3) بالسيرفر

الحالة: **خطة فقط، لم يُنفَّذ منها شيء.** الأكواد هنا هي العقد المقترح، ولم تُجرَّب بعد.

## 1. المطلوب (المتطلب ٢٢)

- النقاط على الخريطة هي الفروع المنشورة.
- الضغط على نقطة يعرض بطاقة الفرع (الاسم والمنطقة)، والضغط على البطاقة يفتح صفحة العيادة.
- زر تحديد الموقع في الأسفل.
- إذا رُفضت صلاحية الموقع، تفتح الخريطة على الكويت بدون موقع المريض.
- إذا لا توجد فروع، تظهر الخريطة فارغة.

## 2. قرارات قبل التنفيذ

| القرار | المقترح | السبب |
|---|---|---|
| مكتبة الخريطة | `google_maps_flutter` | السيرفر يعطي روابط وإحداثيات من خرائط جوجل |
| الموقع | `geolocator` | صلاحية وموقع حالي على المنصتين |
| مفاتيح Google Maps | مفتاح لـ Android وآخر لـ iOS، مقيّدان باسم الحزمة `com.urclinic.patient` | يحتاج حساب Google Cloud مع فوترة مفعّلة |

البديل بدون مفتاح هو `flutter_map` مع OpenStreetMap، لكن خوادمه العامة لها سياسة استخدام لا تناسب تطبيقاً تجارياً دون مزوّد خرائط.

**تغيير في النطاق:** CLAUDE.md يقول «صورة ثابتة، لا Google Maps ولا صلاحية موقع». هذه الخطة تلغي ذلك، ويُحدَّث السطر عند التنفيذ.

## 3. البيانات

| الطلب | نأخذ منه |
|---|---|
| `GET /map` | `id` و`clinicName` و`branchName` و`areaId` و`coordinates` |
| `GET /areas` | اسم المنطقة حسب `areaId` (موجودة داخل المحافظات) |

- الطلبان بالتوازي، ومرة واحدة لكل فتح للشاشة.
- فشل `/areas` لا يُفشل الخريطة. تظهر البطاقة بدون اسم المنطقة.
- الفرع الذي `coordinates` فيه `null` لا تظهر له نقطة، ويُسجَّل عدده بـ `developer.log`. إصلاحه من السيرفر أو بحفظ رابط كامل للفرع.
- `/map` لا يعطي صورة، فتبقى `AppThumb` البديلة في البطاقة.

## 4. البنية

```
view (MapScreen) → MapCubit → MapRepository (/map + /areas)
                            → LocationDataSource (geolocator)
```

```
lib/
  data/
    models/       geo_point.dart · map_branch.dart
    datasources/  location_datasource.dart
    repositories/ map_repository.dart · api_map_repository.dart
  features/map/
    cubit/        map_cubit.dart · map_state.dart
    view/         map_screen.dart          (الشاشة فقط)
    widgets/      map_canvas.dart · map_top_bar.dart · map_branch_card.dart · map_skeleton.dart
```

`MapRepository` مستقل (مثل `HomeRepository`)، وتُحذف `mapBranches()` من `ClinicRepository`. الـ Cubit لا يعرف `google_maps_flutter` ولا `geolocator`، فيمكن تغيير المكتبة واختباره بدون جهاز.

## 5. الكود

### Models

```dart
class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  /// Where the map opens without the patient's location.
  static const kuwait = GeoPoint(29.3117, 47.4818);

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

class MapBranch extends Equatable {
  const MapBranch({
    required this.id,
    required this.label,
    required this.area,
    required this.position,
  });

  final String id;

  /// "عيادة تجريبية ١ – فرع السالمية"
  final String label;
  final String area;
  final GeoPoint position;

  @override
  List<Object?> get props => [id, label, area, position];
}
```

### Repository

```dart
abstract interface class MapRepository {
  /// Published branches that have coordinates.
  Future<List<MapBranch>> branches();

  /// The loaded branches in [lang], with no request. Null before the first load.
  List<MapBranch>? localized(String lang);
}

class ApiMapRepository implements MapRepository {
  ApiMapRepository(this._dio);

  final Dio _dio;

  // Kept in both languages so a language switch needs no request.
  List<Map<String, dynamic>>? _markers;
  Map<int, Object?> _areas = const {};

  @override
  Future<List<MapBranch>> branches() async {
    final areas = _loadAreas();
    final r = await _dio.get<List<dynamic>>('/map');
    _markers = (r.data ?? const []).cast<Map<String, dynamic>>();
    _areas = await areas;
    return _build(r.requestOptions.headers['X-Locale'] == 'en' ? 'en' : 'ar');
  }

  @override
  List<MapBranch>? localized(String lang) =>
      _markers == null ? null : _build(lang);

  /// Area names are optional: the pins still show without them.
  Future<Map<int, Object?>> _loadAreas() async {
    try {
      final r = await _dio.get<List<dynamic>>('/areas');
      return {
        for (final g in r.data ?? const [])
          for (final a in g['areas'] as List) a['id'] as int: a['name'],
      };
    } on DioException catch (e, s) {
      developer.log('Areas failed', error: e, stackTrace: s);
      return const {};
    }
  }

  List<MapBranch> _build(String lang) => [
    for (final m in _markers!)
      if (m['coordinates'] case {
        'latitude': final num lat,
        'longitude': final num lng,
      })
        MapBranch(
          id: '${m['id']}',
          label: [
            serverText(m['clinicName'], lang),
            serverText(m['branchName'], lang),
          ].where((t) => t.isNotEmpty).join(' – '),
          area: serverText(_areas[m['areaId']], lang),
          position: GeoPoint(lat.toDouble(), lng.toDouble()),
        ),
  ];
}
```

### مصدر الموقع

```dart
abstract interface class LocationDataSource {
  /// Null when location is off, refused or unavailable.
  Future<GeoPoint?> current();
}

class DeviceLocationDataSource implements LocationDataSource {
  @override
  Future<GeoPoint?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 10),
        ),
      );
      return GeoPoint(p.latitude, p.longitude);
    } catch (e, s) {
      developer.log('Location failed', error: e, stackTrace: s);
      return null;
    }
  }
}
```

### State و Cubit

```dart
enum MapStatus { loading, ready, failure }

class MapState extends Equatable {
  const MapState({
    this.status = MapStatus.loading,
    this.branches = const [],
    this.selectedId,
    this.userLocation,
    this.focusRequest = 0,
    this.offline = false,
  });

  final MapStatus status;
  final List<MapBranch> branches;
  final String? selectedId;
  final GeoPoint? userLocation;

  /// Grows on every "move the camera to me", even to the same point.
  final int focusRequest;
  final bool offline;

  MapBranch? get selected =>
      branches.where((b) => b.id == selectedId).firstOrNull;

  MapState copyWith({
    MapStatus? status,
    List<MapBranch>? branches,
    String? Function()? selectedId,
    GeoPoint? userLocation,
    int? focusRequest,
    bool? offline,
  }) => MapState(
    status: status ?? this.status,
    branches: branches ?? this.branches,
    selectedId: selectedId == null ? this.selectedId : selectedId(),
    userLocation: userLocation ?? this.userLocation,
    focusRequest: focusRequest ?? this.focusRequest,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props =>
      [status, branches, selectedId, userLocation, focusRequest, offline];
}

class MapCubit extends Cubit<MapState> {
  MapCubit(this._repo, this._location) : super(const MapState()) {
    load();
    locate(); // does not block the pins while the permission dialog is open
  }

  final MapRepository _repo;
  final LocationDataSource _location;

  Future<void> load() async {
    emit(state.copyWith(status: MapStatus.loading));
    try {
      final branches = await _repo.branches();
      if (isClosed) return;
      emit(state.copyWith(status: MapStatus.ready, branches: branches));
    } catch (e, s) {
      developer.log('Map load failed', error: e, stackTrace: s);
      if (isClosed) return;
      emit(state.copyWith(
        status: MapStatus.failure,
        offline: isNetworkError(e),
      ));
    }
  }

  void select(String id) => emit(state.copyWith(selectedId: () => id));

  /// "حدد موقعي": closes the card and moves to the patient.
  Future<void> locate() async {
    emit(state.copyWith(selectedId: () => null));
    final point = await _location.current();
    if (isClosed || point == null) return;
    emit(state.copyWith(
      userLocation: point,
      focusRequest: state.focusRequest + 1,
    ));
  }

  void relocalize(String lang) {
    final branches = _repo.localized(lang);
    if (branches != null) emit(state.copyWith(branches: branches));
  }
}
```

### قلب الودجت `MapCanvas`

`StatefulWidget` لأنه يملك `GoogleMapController` وصور النقاط فقط.

```dart
BlocListener<MapCubit, MapState>(
  listenWhen: (a, b) => a.focusRequest != b.focusRequest,
  listener: (_, s) => _moveTo(s.userLocation!),
  child: GoogleMap(
    initialCameraPosition: _initialCamera, // الكويت، zoom 10
    onMapCreated: _onMapCreated, // ينتقل للموقع إن وصل قبل جاهزية الخريطة
    myLocationEnabled: state.userLocation != null,
    myLocationButtonEnabled: false,
    zoomControlsEnabled: false,
    mapToolbarEnabled: false,
    markers: {
      for (final b in state.branches)
        Marker(
          markerId: MarkerId(b.id),
          position: LatLng(b.position.latitude, b.position.longitude),
          icon: b.id == state.selectedId ? _selectedPin : _pin,
          consumeTapEvents: true,
          onTap: () => context.read<MapCubit>().select(b.id),
        ),
    },
  ),
)
```

`MapScreen` يبقى: `BlocProvider`، و`BlocListener` للغة (مثل `ClinicScreen`)، و`Stack` فيه الخريطة والشريط العلوي وزر الموقع والبطاقة، مع `MapSkeleton` أثناء التحميل و`AppErrorView` عند الفشل.

## 6. إعداد المنصات

- **Android:**
  - في `AndroidManifest.xml`: صلاحيتا `ACCESS_FINE_LOCATION` و`ACCESS_COARSE_LOCATION`.
  - المفتاح `com.google.android.geo.API_KEY` يُمرَّر بـ `manifestPlaceholders` من `local.properties`.
- **iOS:**
  - في `Info.plist`: `NSLocationWhenInUseUsageDescription`.
  - في `AppDelegate.swift`: `GMSServices.provideAPIKey`، والمفتاح من `xcconfig` غير مرفوع إلى Git.
  - التأكد من أقل إصدار iOS تطلبه المكتبة.
- **Codemagic:** المفتاح متغيّر سري، ويُكتب في `xcconfig` قبل البناء.

## 7. خطوات التنفيذ

1. **البيانات:** الـ Models و`MapRepository` واختباراته بـ `FakeApi` (الفروع بدون إحداثيات، وفشل `/areas`، واللغتان).
2. **المنطق:** `LocationDataSource` و`MapCubit` واختباراته (رفض الموقع، والفشل، والاختيار).
3. **المنصات:** `flutter pub add google_maps_flutter geolocator`، ثم المفاتيح والصلاحيات.
4. **الواجهة:** فصل الودجات إلى `widgets/`، وصورتا النقطة (`pin.png` و`pin_selected.png`) من تصميم الديمو، وتسجيل الاثنين الجديدين في `app.dart`.
5. **التنظيف:** حذف `mapBranches()` و`mapX` و`mapY` وبيانات الخريطة الوهمية و`map.svg` ومعامل `selectFirst`.
6. **التوثيق:** CLAUDE.md و SCREENS.md و ARCHITECTURE.md (إزالة `map` من المخالفات).

الخطوتان ١ و٢ لا تحتاجان مفاتيح، ويمكن البدء بهما مباشرة.

## 8. التحقق

- `flutter analyze` و`flutter test --exclude-tags golden`.
- على جهاز Android و iPhone: السماح بالموقع، ورفضه، وإغلاق خدمة الموقع، وبدون إنترنت، وتغيير اللغة، وفتح صفحة العيادة من البطاقة.

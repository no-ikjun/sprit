import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/apis/services/location.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/map_marker.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  NaverMapController? _controller;
  final List<MapMarker> _markers = [];
  NOverlayImage? _pinIcon;
  NLatLng? _userPosition;
  NLatLng? _initialPosition;
  static const _fallback = NLatLng(37.5666, 126.9790);

  final GlobalKey _mapAreaKey = GlobalKey();
  final _bubbleKey = GlobalKey<MarkerBubbleOverlayState>(); // 말풍선 위치 갱신용
  MapMarker? _selected; // 선택된 마커
  bool _bubbleVisible = false;

  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _prepareInitialPosition();
  }

  @override
  void dispose() {
    for (final m in _markers) {
      m.remove(); // 내부에서 NOverlayInfo로 안전 삭제
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(label: '독서 스팟 찾기'),
            Expanded(
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      key: _mapAreaKey,
                      width: Scaler.width(0.85, context),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: List.generate(
                          1,
                          (index) => BoxShadow(
                            color:
                                const Color(0x0D000000).withValues(alpha: 0.05),
                            offset: const Offset(0, 0),
                            blurRadius: 3,
                            spreadRadius: 0,
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _initialPosition == null
                            ? Center(
                                child: usesUIKit
                                    ? const PlatformSpinner(radius: 18)
                                    : const CircularProgressIndicator())
                            : Stack(
                                children: [
                                  NaverMap(
                                    options: NaverMapViewOptions(
                                      locationButtonEnable: true,
                                      initialCameraPosition: NCameraPosition(
                                        target: _initialPosition!,
                                        zoom: 12,
                                      ),
                                    ),
                                    onMapReady: _onMapReady,
                                    onCameraChange: (_, __) => _bubbleKey
                                        .currentState
                                        ?.updatePosition(),
                                    onCameraIdle: () => _bubbleKey.currentState
                                        ?.updatePosition(),
                                  ),

                                  // 말풍선 위젯 오버레이 (선택된 마커가 있을 때만)
                                  if (_controller != null && _selected != null)
                                    MarkerBubbleOverlay(
                                      key: _bubbleKey,
                                      controller: _controller!,
                                      target: _selected!.position,
                                      name: _selected!.name,
                                      address: _selected!.address,
                                      visible: _bubbleVisible,
                                    ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  if (_controller != null)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: Scaler.height(0.05, context),
                        ),
                        child: InkWell(
                          onTap: _isSearching
                              ? null
                              : () => _search(initial: false),
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: Container(
                            height: 40,
                            decoration: BoxDecoration(
                              color: ColorSet.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  offset: const Offset(0, 0),
                                  blurRadius: 4,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                            ),
                            child: _isSearching
                                ? const SizedBox(
                                    width: 100,
                                    height: 16,
                                    child: PlatformSpinner(radius: 8),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '현재 위치에서 검색',
                                        style: TextStyles.timerLeaveButtonStyle,
                                      ),
                                      const SizedBox(
                                        width: 6,
                                      ),
                                      SvgPicture.asset(
                                        'assets/images/location_define_icon.svg',
                                        colorFilter: usesUIKit
                                            ? const ColorFilter.mode(
                                                ColorSet.textAction,
                                                BlendMode.srcIn)
                                            : null,
                                        width: 16,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onMapReady(NaverMapController controller) {
    if (!mounted) return;
    setState(() => _controller = controller);
    // Reuse the GPS fix. The fallback camera target is never a user location.
    controller.setMyLocationTracker(_SpotLocationTracker(() async {
      final position = _userPosition ?? await _currentPosition();
      if (!mounted || _controller != controller) return null;
      if (position == null) {
        controller.setLocationTrackingMode(NLocationTrackingMode.none);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('현재 위치를 확인할 수 없어요. 위치 설정을 확인해 주세요.'),
        ));
      }
      _userPosition = null;
      return position;
    }));
    if (_userPosition != null) {
      controller.setLocationTrackingMode(NLocationTrackingMode.noFollow);
    }
    _search(initial: true);
  }

  /// 위치 서비스/권한을 확인하고 필요 시 요청
  Future<bool> _ensureLocationPermission() async {
    // 위치 서비스(GPS) 켜짐 여부
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    // 권한 상태 확인
    LocationPermission permission = await Geolocator.checkPermission();

    // 요청(denied면 한 번 더 요청)
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }

    // 영구 거부 처리
    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<void> _search({required bool initial}) async {
    final controller = _controller;
    if (controller == null || _isSearching || !mounted) return;
    setState(() => _isSearching = true);
    try {
      final camera = await controller
          .getCameraPosition()
          .timeout(const Duration(seconds: 5));
      if (!mounted || controller != _controller) return;
      final center = initial ? _initialPosition! : camera.target;
      final locations = await LocationService.getLocationList(
        center.latitude.toString(),
        center.longitude.toString(),
        initial ? _computeViewportRadiusMeters(camera) : 50000000,
        camera.zoom.round(),
        initial ? null : 200,
      ).timeout(const Duration(seconds: 10));
      if (!mounted || controller != _controller) return;
      for (final marker in _markers) {
        await marker.remove();
        if (!mounted || controller != _controller) return;
      }
      _markers.clear();
      setState(() {
        _selected = null;
        _bubbleVisible = false;
      });
      if (locations.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(initial ? '근처 위치 정보가 없습니다.' : '현재 화면 기준 근처 위치 정보가 없습니다.'),
        ));
        return;
      }
      // Render the shared SVG once per map, instead of once per location.
      final icon = _pinIcon ??= await NOverlayImage.fromWidget(
        context: context,
        widget: SvgPicture.asset('assets/images/location_pin_icon.svg',
            width: 34, fit: BoxFit.contain),
      );
      if (!mounted || controller != _controller) return;
      for (final (index, item) in locations.indexed) {
        final marker = MapMarker(
            id: 'loc_$index',
            name: item.name,
            address: item.address,
            position: NLatLng(item.latitude, item.longitude));
        await marker.addTo(
            controller: controller,
            icon: icon,
            onTap: () {
              if (!mounted) return;
              setState(() {
                _bubbleVisible = _selected != marker || !_bubbleVisible;
                _selected = marker;
              });
            });
        if (!mounted || controller != _controller) {
          await marker.remove();
          return;
        }
        _markers.add(marker);
      }
    } catch (e) {
      debugPrint('위치 목록 표시 실패: $e');
      if (mounted && controller == _controller) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('독서 스팟을 불러오지 못했어요. 지도에서 다시 검색해 주세요.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<NLatLng?> _currentPosition() async {
    try {
      final allowed =
          await _ensureLocationPermission().timeout(const Duration(seconds: 8));
      if (!allowed || !mounted) return null;
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 6)),
      );
      return NLatLng(pos.latitude, pos.longitude);
    } catch (e) {
      debugPrint('현재 위치 가져오기 실패: $e');
      return null;
    }
  }

  Future<void> _prepareInitialPosition() async {
    // A late result must not move the camera after the reader starts panning.
    final position = await _currentPosition()
        .timeout(const Duration(seconds: 8), onTimeout: () => null);
    if (!mounted) return;
    _userPosition = position;
    setState(() => _initialPosition = position ?? _fallback);
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('현재 위치를 확인할 수 없어 서울시청 주변을 보여드려요.'),
      ));
    }
  }

  // 현재 뷰포트 반경(m) 계산
  int _computeViewportRadiusMeters(NCameraPosition cam) {
    final meterPerDp = _controller!.getMeterPerDpAtLatitude(
      latitude: cam.target.latitude,
      zoom: cam.zoom,
    );

    // 지도 위젯의 가로/세로(dp) (논리 픽셀 == dp)
    final size = _mapAreaKey.currentContext?.size ?? MediaQuery.sizeOf(context);
    final w = size.width;
    final h = size.height;

    // 뷰포트 대각선의 절반 ≈ 화면 반경 → m로 변환
    final halfDiagDp = 0.5 * math.sqrt(w * w + h * h);
    final radiusMeters = (halfDiagDp * meterPerDp).round();
    return math.max(1, radiusMeters);
  }
}

// Keep the map's heading and location streams, but bound the initial fix and
// retries from the built-in recenter button just like the initial map load.
class _SpotLocationTracker extends NDefaultMyLocationTracker {
  _SpotLocationTracker(this.locate);

  final Future<NLatLng?> Function() locate;

  @override
  Future<NLatLng?> startLocationService() => locate();
}

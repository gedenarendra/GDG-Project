// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'camera_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cameras)
final camerasProvider = CamerasProvider._();

final class CamerasProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<CameraDescription>>,
          List<CameraDescription>,
          FutureOr<List<CameraDescription>>
        >
    with
        $FutureModifier<List<CameraDescription>>,
        $FutureProvider<List<CameraDescription>> {
  CamerasProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'camerasProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$camerasHash();

  @$internal
  @override
  $FutureProviderElement<List<CameraDescription>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<CameraDescription>> create(Ref ref) {
    return cameras(ref);
  }
}

String _$camerasHash() => r'1e022ec3aa0174838577a052f0b812e29e5f1a46';

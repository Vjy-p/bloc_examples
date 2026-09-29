import 'package:camera/camera.dart';

typedef CameraImageCallback = Future<void> Function(CameraImage image);

class CameraService {
  CameraController? _controller;
  CameraDescription? _camera;

  CameraController? get controller => _controller;

  CameraDescription? get camera => _camera;

  Future<void> initialize({required CameraImageCallback onImage}) async {
    final cameras = await availableCameras();

    if (cameras.isEmpty) {
      throw CameraException('NoCamera', 'No camera available');
    }

    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _camera = frontCamera;

    final controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21,
    );

    _controller = controller;

    await controller.initialize();

    await controller.startImageStream(onImage);
  }

  Future<void> stopImageStream() async {
    final controller = _controller;

    if (controller == null) {
      return;
    }

    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }
  }

  Future<void> resumeImageStream(CameraImageCallback onImage) async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (!controller.value.isStreamingImages) {
      await controller.startImageStream(onImage);
    }
  }

  Future<XFile> takePicture() async {
    final controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      throw CameraException(
        'CameraNotInitialized',
        'Camera is not initialized',
      );
    }

    if (controller.value.isStreamingImages) {
      await controller.stopImageStream();
    }

    return controller.takePicture();
  }

  Future<void> dispose() async {
    try {
      await _controller?.dispose();
    } catch (_) {}

    _controller = null;
    _camera = null;
  }
}

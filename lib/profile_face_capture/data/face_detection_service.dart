// import 'dart:typed_data';
// import 'dart:ui';

// import 'package:camera/camera.dart';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

// class FaceDetectionService {
//   late final FaceDetector _detector;

//   bool _initialized = false;

//   FaceDetectionService() {
//     _detector = FaceDetector(
//       options: FaceDetectorOptions(
//         performanceMode: FaceDetectorMode.fast,
//         enableLandmarks: true,
//         enableContours: false,
//         enableClassification: true,
//         enableTracking: true,
//         minFaceSize: 0.15,
//       ),
//     );

//     _initialized = true;
//   }

//   Future<List<Face>> process(
//     CameraImage image,
//     CameraDescription camera,
//   ) async {
//     if (!_initialized) {
//       return [];
//     }

//     final inputImage = _convertImage(image, camera);

//     if (inputImage == null) {
//       return [];
//     }

//     return _detector.processImage(inputImage);
//   }

//   InputImage? _convertImage(CameraImage image, CameraDescription camera) {
//     final rotation = InputImageRotationValue.fromRawValue(
//       camera.sensorOrientation,
//     );

//     if (rotation == null) {
//       return null;
//     }

//     final format = InputImageFormatValue.fromRawValue(image.format.raw);

//     if (format == null) {
//       return null;
//     }

//     final bytes = _concatenatePlanes(image.planes);

//     final metadata = InputImageMetadata(
//       size: Size(image.width.toDouble(), image.height.toDouble()),
//       rotation: rotation,
//       format: format,
//       bytesPerRow: image.planes.first.bytesPerRow,
//     );

//     return InputImage.fromBytes(bytes: bytes, metadata: metadata);
//   }

//   Uint8List _concatenatePlanes(List<Plane> planes) {
//     final builder = BytesBuilder();

//     for (final plane in planes) {
//       builder.add(plane.bytes);
//     }

//     return builder.toBytes();
//   }

//   Future<void> dispose() async {
//     await _detector.close();

//     _initialized = false;
//   }
// }

// import 'dart:math' as math;

// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

// class FaceValidation {
//   final FaceCaptureValidationStatus status;
//   final String message;

//   const FaceValidation({required this.status, required this.message});

//   bool get isValid => status == FaceCaptureValidationStatus.ready;
// }

// enum FaceCaptureValidationStatus {
//   noFace,
//   multipleFaces,
//   moveCloser,
//   moveAway,
//   centerFace,
//   lookStraight,
//   keepEyesOpen,
//   removeGlasses,
//   ready,
// }

// class FaceValidator {
//   const FaceValidator();

//   FaceValidation validate({
//     required List<Face> faces,
//     required double imageWidth,
//     required double imageHeight,
//   }) {
//     if (faces.isEmpty) {
//       return const FaceValidation(
//         status: FaceCaptureValidationStatus.noFace,
//         message: 'Place your face inside the circle',
//       );
//     }

//     if (faces.length > 1) {
//       return const FaceValidation(
//         status: FaceCaptureValidationStatus.multipleFaces,
//         message: 'Only one face should be visible',
//       );
//     }

//     final face = faces.first;

//     final rect = face.boundingBox;

//     final widthRatio = rect.width / imageWidth;

//     final heightRatio = rect.height / imageHeight;

//     if (widthRatio < 0.20 || heightRatio < 0.20) {
//       return const FaceValidation(
//         status: FaceCaptureValidationStatus.moveCloser,
//         message: 'Move closer',
//       );
//     }

//     if (widthRatio > 0.70 || heightRatio > 0.80) {
//       return const FaceValidation(
//         status: FaceCaptureValidationStatus.moveAway,
//         message: 'Move slightly away',
//       );
//     }

//     final headY = face.headEulerAngleY ?? 0;

//     final headZ = face.headEulerAngleZ ?? 0;

//     if (headY.abs() > 10 || headZ.abs() > 10) {
//       return const FaceValidation(
//         status: FaceCaptureValidationStatus.lookStraight,
//         message: 'Look straight at the camera',
//       );
//     }

//     final leftEye = face.leftEyeOpenProbability;

//     final rightEye = face.rightEyeOpenProbability;

//     if (leftEye != null &&
//         rightEye != null &&
//         (leftEye < 0.5 || rightEye < 0.5)) {
//       return const FaceValidation(
//         status: FaceCaptureValidationStatus.keepEyesOpen,
//         message: 'Keep both eyes open',
//       );
//     }

//     final centerX = imageWidth / 2;

//     final centerY = imageHeight / 2;

//     final faceCenterX = rect.center.dx;

//     final faceCenterY = rect.center.dy;

//     final dx = faceCenterX - centerX;

//     final dy = faceCenterY - centerY;

//     final distance = math.sqrt(dx * dx + dy * dy);

//     final allowed = math.min(imageWidth, imageHeight) * 0.15;

//     if (distance > allowed) {
//       return const FaceValidation(
//         status: FaceCaptureValidationStatus.centerFace,
//         message: 'Place your face inside the circle',
//       );
//     }

//     return const FaceValidation(
//       status: FaceCaptureValidationStatus.ready,
//       message: 'Hold still...',
//     );
//   }
// }

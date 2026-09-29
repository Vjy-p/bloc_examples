// import 'dart:async';

// import 'package:bloc/bloc.dart';
// import 'package:bloc_examples/profile_face_capture/data/camera_service.dart';
// import 'package:bloc_examples/profile_face_capture/data/face_detection_service.dart';
// import 'package:bloc_examples/profile_face_capture/data/face_validation.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter/foundation.dart';
// import 'package:permission_handler/permission_handler.dart';

// import 'face_capture_state.dart';

// class FaceCaptureCubit extends Cubit<FaceCaptureState> {
//   FaceCaptureCubit({
//     CameraService? cameraService,
//     FaceDetectionService? faceDetectionService,
//     FaceValidator? faceValidator,
//   }) : _cameraService = cameraService ?? CameraService(),
//        _faceDetectionService = faceDetectionService ?? FaceDetectionService(),
//        _faceValidator = faceValidator ?? const FaceValidator(),
//        super(const FaceCaptureState());

//   final CameraService _cameraService;

//   final FaceDetectionService _faceDetectionService;

//   final FaceValidator _faceValidator;

//   bool _processingFrame = false;

//   bool _disposed = false;

//   int _validFrames = 0;

//   static const int requiredValidFrames = 8;

//   Future<void> initialize() async {
//     if (_disposed) {
//       return;
//     }

//     emit(
//       state.copyWith(
//         status: FaceCaptureStatus.requestingPermission,
//         message: 'Checking camera permission...',
//       ),
//     );

//     final permission = await Permission.camera.status;

//     if (permission.isDenied) {
//       final result = await Permission.camera.request();

//       if (result.isDenied) {
//         emit(
//           state.copyWith(
//             status: FaceCaptureStatus.permissionDenied,
//             message: 'Camera permission is required.',
//           ),
//         );

//         return;
//       }

//       if (result.isPermanentlyDenied) {
//         emit(
//           state.copyWith(
//             status: FaceCaptureStatus.permissionPermanentlyDenied,
//             message: 'Camera permission is permanently denied.',
//           ),
//         );

//         return;
//       }
//     }

//     if (permission.isPermanentlyDenied) {
//       emit(
//         state.copyWith(
//           status: FaceCaptureStatus.permissionPermanentlyDenied,
//           message: 'Camera permission is permanently denied.',
//         ),
//       );

//       return;
//     }

//     await _initializeCamera();
//   }

//   Future<void> _initializeCamera() async {
//     emit(
//       state.copyWith(
//         status: FaceCaptureStatus.initializing,
//         message: 'Starting camera...',
//       ),
//     );

//     try {
//       await _cameraService.initialize(onImage: processFrame);

//       if (_disposed) {
//         return;
//       }

//       emit(
//         state.copyWith(
//           status: FaceCaptureStatus.ready,
//           cameraController: _cameraService.controller,
//           message: 'Position your face inside the circle',
//         ),
//       );
//     } on CameraException catch (e) {
//       emit(
//         state.copyWith(
//           status: FaceCaptureStatus.error,
//           message: e.description ?? 'Unable to start camera',
//         ),
//       );
//     } catch (e) {
//       emit(
//         state.copyWith(
//           status: FaceCaptureStatus.error,
//           message: 'Camera initialization failed',
//         ),
//       );
//     }
//   }

//   Future<void> processFrame(CameraImage image) async {
//     if (_disposed ||
//         _processingFrame ||
//         state.status == FaceCaptureStatus.capturing) {
//       return;
//     }

//     final camera = _cameraService.camera;

//     if (camera == null) {
//       return;
//     }

//     _processingFrame = true;

//     try {
//       final faces = await _faceDetectionService.process(image, camera);

//       if (_disposed) {
//         return;
//       }

//       final result = _faceValidator.validate(
//         faces: faces,
//         imageWidth: image.width.toDouble(),
//         imageHeight: image.height.toDouble(),
//       );

//       final newStatus = _mapValidationStatus(result.status);

//       if (result.isValid) {
//         _validFrames++;
//       } else {
//         _validFrames = 0;
//       }

//       emit(
//         state.copyWith(
//           status: newStatus,
//           message: result.message,
//           isFaceValid: result.isValid,
//         ),
//       );

//       if (_validFrames >= requiredValidFrames) {
//         await capture();
//       }
//     } catch (e) {
//       debugPrint('Face processing error: $e');
//     } finally {
//       _processingFrame = false;
//     }
//   }

//   FaceCaptureStatus _mapValidationStatus(FaceCaptureValidationStatus status) {
//     switch (status) {
//       case FaceCaptureValidationStatus.noFace:
//         return FaceCaptureStatus.noFace;

//       case FaceCaptureValidationStatus.multipleFaces:
//         return FaceCaptureStatus.multipleFaces;

//       case FaceCaptureValidationStatus.moveCloser:
//         return FaceCaptureStatus.moveCloser;

//       case FaceCaptureValidationStatus.moveAway:
//         return FaceCaptureStatus.moveAway;

//       case FaceCaptureValidationStatus.centerFace:
//         return FaceCaptureStatus.centerFace;

//       case FaceCaptureValidationStatus.lookStraight:
//         return FaceCaptureStatus.lookStraight;

//       case FaceCaptureValidationStatus.keepEyesOpen:
//         return FaceCaptureStatus.keepEyesOpen;

//       case FaceCaptureValidationStatus.removeGlasses:
//         return FaceCaptureStatus.removeGlasses;

//       case FaceCaptureValidationStatus.ready:
//         return FaceCaptureStatus.validating;
//     }
//   }

//   Future<void> capture() async {
//     if (_disposed || state.status == FaceCaptureStatus.capturing) {
//       return;
//     }

//     emit(
//       state.copyWith(
//         status: FaceCaptureStatus.capturing,
//         message: 'Capturing...',
//       ),
//     );

//     try {
//       final file = await _cameraService.takePicture();

//       if (_disposed) {
//         return;
//       }

//       emit(
//         state.copyWith(
//           status: FaceCaptureStatus.captured,
//           capturedFile: file,
//           message: 'Photo captured successfully',
//           isFaceValid: true,
//         ),
//       );
//     } catch (e) {
//       _validFrames = 0;

//       emit(
//         state.copyWith(
//           status: FaceCaptureStatus.error,
//           message: 'Unable to capture photo',
//         ),
//       );
//     }
//   }

//   Future<void> pause() async {
//     if (_disposed) {
//       return;
//     }

//     try {
//       await _cameraService.stopImageStream();

//       _validFrames = 0;
//     } catch (e) {
//       debugPrint('Camera pause error: $e');
//     }
//   }

//   Future<void> resume() async {
//     if (_disposed) {
//       return;
//     }

//     try {
//       _validFrames = 0;

//       await _cameraService.resumeImageStream(processFrame);
//     } catch (e) {
//       debugPrint('Camera resume error: $e');
//     }
//   }

//   void reset() {
//     _validFrames = 0;

//     emit(
//       state.copyWith(
//         status: FaceCaptureStatus.ready,
//         capturedFile: null,
//         message: 'Position your face inside the circle',
//         isFaceValid: false,
//       ),
//     );
//   }

//   Future openCameraSettings() async {
//     final result = await Permission.camera.request();
//     if (result == PermissionStatus.denied ||
//         result == PermissionStatus.permanentlyDenied) {
//       await openAppSettings();
//       final afterResults = await Permission.camera.request();
//       if (afterResults == PermissionStatus.granted ||
//           afterResults == PermissionStatus.limited) {
//         await _initializeCamera();
//       }
//     }
//   }

//   @override
//   Future<void> close() async {
//     _disposed = true;

//     try {
//       await _cameraService.dispose();

//       await _faceDetectionService.dispose();
//     } catch (_) {}

//     return super.close();
//   }
// }

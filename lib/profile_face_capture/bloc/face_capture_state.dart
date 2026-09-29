import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';

enum FaceCaptureStatus {
  initial,
  requestingPermission,
  permissionDenied,
  permissionPermanentlyDenied,
  initializing,
  ready,

  noFace,
  multipleFaces,
  moveCloser,
  moveAway,
  centerFace,
  lookStraight,
  keepEyesOpen,
  removeGlasses,

  validating,
  capturing,
  captured,
  error,
}

class FaceCaptureState extends Equatable {
  final FaceCaptureStatus status;
  final CameraController? cameraController;
  final XFile? capturedFile;
  final String message;
  final bool isFaceValid;

  const FaceCaptureState({
    this.status = FaceCaptureStatus.initial,
    this.cameraController,
    this.capturedFile,
    this.message = '',
    this.isFaceValid = false,
  });

  FaceCaptureState copyWith({
    FaceCaptureStatus? status,
    CameraController? cameraController,
    XFile? capturedFile,
    String? message,
    bool? isFaceValid,
  }) {
    return FaceCaptureState(
      status: status ?? this.status,
      cameraController: cameraController ?? this.cameraController,
      capturedFile: capturedFile ?? this.capturedFile,
      message: message ?? this.message,
      isFaceValid: isFaceValid ?? this.isFaceValid,
    );
  }

  @override
  List<Object?> get props => [
    status,
    cameraController,
    capturedFile,
    message,
    isFaceValid,
  ];
}

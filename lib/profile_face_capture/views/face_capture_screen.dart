// import 'package:bloc_examples/profile_face_capture/bloc/face_capture_cubit.dart';
// import 'package:bloc_examples/profile_face_capture/bloc/face_capture_state.dart';
// import 'package:bloc_examples/profile_face_capture/views/face_overlay.dart';
// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// class FaceCapturePage extends StatefulWidget {
//   const FaceCapturePage({super.key});

//   @override
//   State<FaceCapturePage> createState() => _FaceCapturePageState();
// }

// class _FaceCapturePageState extends State<FaceCapturePage>
//     with WidgetsBindingObserver {
//   @override
//   void initState() {
//     super.initState();

//     WidgetsBinding.instance.addObserver(this);
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     final cubit = context.read<FaceCaptureCubit>();

//     if (state == AppLifecycleState.inactive) {
//       cubit.pause();
//     }

//     if (state == AppLifecycleState.resumed) {
//       cubit.resume();
//     }
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);

//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: BlocConsumer<FaceCaptureCubit, FaceCaptureState>(
//         listener: (context, state) {
//           if (state.status == FaceCaptureStatus.captured) {
//             final file = state.capturedFile;

//             if (file != null) {
//               Navigator.pop(context, file.path);
//             }
//           }

//           if (state.status == FaceCaptureStatus.permissionDenied) {
//             openCameraSettings();
//           }
//         },
//         builder: (context, state) {
//           return _buildContent(context, state);
//         },
//       ),
//     );
//   }

//   Widget _buildContent(BuildContext context, FaceCaptureState state) {
//     final controller = state.cameraController;

//     if (state.status == FaceCaptureStatus.initial ||
//         state.status == FaceCaptureStatus.initializing) {
//       return const Center(
//         child: CircularProgressIndicator(color: Colors.white),
//       );
//     }

//     if (controller == null || !controller.value.isInitialized) {
//       return _buildError(state.message);
//     }

//     return Stack(
//       fit: StackFit.expand,
//       children: [
//         Center(child: CameraPreview(controller)),

//         CustomPaint(painter: FaceOverlay(isValid: state.isFaceValid)),

//         _buildTopMessage(state),

//         _buildCloseButton(),

//         if (state.status == FaceCaptureStatus.capturing) _buildCapturing(),

//         if (state.status == FaceCaptureStatus.error) _buildError(state.message),
//       ],
//     );
//   }

//   Widget _buildTopMessage(FaceCaptureState state) {
//     final valid = state.isFaceValid;

//     return Positioned(
//       top: 80,
//       left: 24,
//       right: 24,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         decoration: BoxDecoration(
//           color: Colors.black.withOpacity(0.55),
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Text(
//           state.message.isEmpty
//               ? 'Position your face inside the circle'
//               : state.message,
//           textAlign: TextAlign.center,
//           style: TextStyle(
//             color: valid ? Colors.green : Colors.white,
//             fontSize: 17,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCloseButton() {
//     return Positioned(
//       top: 45,
//       left: 10,
//       child: SafeArea(
//         child: IconButton(
//           onPressed: () {
//             Navigator.pop(context);
//           },
//           icon: const Icon(Icons.close, color: Colors.white, size: 30),
//         ),
//       ),
//     );
//   }

//   Widget _buildCapturing() {
//     return Container(
//       color: Colors.black.withOpacity(0.45),
//       child: const Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             CircularProgressIndicator(color: Colors.white),
//             SizedBox(height: 20),
//             Text(
//               'Capturing...',
//               style: TextStyle(color: Colors.white, fontSize: 18),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildError(String message) {
//     return Center(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Icon(Icons.error_outline, color: Colors.red, size: 50),
//           const SizedBox(height: 12),
//           Text(
//             message.isEmpty ? 'Camera error' : message,
//             textAlign: TextAlign.center,
//             style: const TextStyle(color: Colors.white),
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: () {
//               context.read<FaceCaptureCubit>().initialize();
//             },
//             child: const Text('Retry'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showPermissionMessage(BuildContext context, String message) {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(message)));
//   }

//   Future openCameraSettings() async {
//     AlertDialog(
//       title: const Text('Camera Permission Required'),
//       content: const Text(
//         'Please enable camera permission '
//         'from Settings to continue.',
//       ),
//       actions: [
//         TextButton(
//           onPressed: () {
//             Navigator.pop(context);
//           },
//           child: const Text('Cancel'),
//         ),
//         ElevatedButton(
//           onPressed: () {
//             context.read<FaceCaptureCubit>().openCameraSettings();
//           },
//           child: const Text('Open Settings'),
//         ),
//       ],
//     );
//   }
// }

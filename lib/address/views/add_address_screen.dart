import 'dart:async';
import 'dart:developer';

import 'package:bloc_examples/address/bloc/address_bloc.dart';
import 'package:bloc_examples/address/bloc/address_event.dart';
import 'package:bloc_examples/address/bloc/address_state.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_text.dart';
import 'package:bloc_examples/utils/custom_text_field.dart';
import 'package:bloc_examples/utils/custom_toast.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key, this.index, this.address});
  final int? index;
  final String? address;

  @override
  State<AddAddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddAddressScreen> {
  final formKey = GlobalKey<FormState>();
  TextEditingController flatNoController = TextEditingController();
  TextEditingController areaController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController pinCodeController = TextEditingController();
  TextEditingController addressController = TextEditingController();

  FocusNode flatNoFocusNode = FocusNode();
  FocusNode areaFocusNode = FocusNode();
  FocusNode cityFocusNode = FocusNode();
  FocusNode pinCodeFocusNode = FocusNode();
  FocusNode addressFocusNode = FocusNode();

  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  static const CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  // static const CameraPosition kLake = CameraPosition(
  //   bearing: 192.8334901395799,
  //   target: LatLng(37.43296265331129, -122.08832357078792),
  //   tilt: 59.440717697143555,
  //   zoom: 19.151926040649414,
  // );

  @override
  void initState() {
    checkLocationPermission();
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (widget.index != null && widget.address != null) {
        addressController.text = widget.address ?? "";
      }
    });
  }

  Future<void> checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      log("Error: Location services are disabled.");
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        log("Error: Location permissions are denied");
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      log(
        "Error: Permissions are permanently denied. We cannot request permissions.",
      );
      return;
    }

    _getLiveLocation();
  }

  @override
  void dispose() {
    flatNoController.dispose();
    areaController.dispose();
    cityController.dispose();
    pinCodeController.dispose();
    addressController.dispose();

    flatNoFocusNode.dispose();
    areaFocusNode.dispose();
    cityFocusNode.dispose();
    pinCodeFocusNode.dispose();
    addressFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        title: customText(
          text: "Address",
          fontSize: 20,
          color: AppColors.text,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Stack(
              children: [
                GoogleMap(
                  mapType: MapType.normal,
                  initialCameraPosition: _kGooglePlex,
                  myLocationButtonEnabled: false,
                  onMapCreated: (GoogleMapController controller) {
                    _controller.complete(controller);
                    log("map created");
                  },
                  onTap: (argument) async {
                    log("on Tap ${argument.latitude} ${argument.longitude}");
                    await getAddressFromLatLng(
                      latitude: argument.latitude,
                      longitude: argument.longitude,
                    );
                  },
                  colorScheme: MapColorScheme.dark,
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: FloatingActionButton.small(
                    shape: const CircleBorder(),
                    backgroundColor: AppColors.muted,
                    onPressed: _getLiveLocation,
                    child: const Icon(
                      Icons.my_location,
                      size: 20,
                      color: AppColors.surface2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(flex: 2, child: formsWidget()),
        ],
      ),
    );
  }

  Future<void> _getLiveLocation() async {
    try {
      // final GoogleMapController controller = await _controller.future;
      // await controller.animateCamera(CameraUpdate.newCameraPosition(_kLake));
      Position position = await Geolocator.getCurrentPosition();
      log("Live Location $position");
      await getAddressFromLatLng(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      log("address ${addressController.text}");
    } catch (e) {
      log("Error Live Location: $e");
      customToast(text: "Could not get live location: $e");
    }
  }

  Future<void> getAddressFromLatLng({
    required double latitude,
    required double longitude,
  }) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(
      latitude,
      longitude,
    );
    if (placemarks.isNotEmpty) {
      String address = "";
      address += placemarks.first.name ?? "";
      address += address.isNotEmpty
          ? (placemarks.first.street?.isNotEmpty == true
                ? ", ${placemarks.first.street}"
                : "")
          : (placemarks.first.street ?? "");
      address += address.isNotEmpty
          ? (placemarks.first.subLocality?.isNotEmpty == true
                ? ", ${placemarks.first.subLocality}"
                : "")
          : (placemarks.first.subLocality ?? "");
      address += address.isNotEmpty
          ? (placemarks.first.locality?.isNotEmpty == true
                ? ", ${placemarks.first.locality}"
                : "")
          : (placemarks.first.locality ?? "");
      address += address.isNotEmpty
          ? (placemarks.first.subAdministrativeArea?.isNotEmpty == true
                ? ", ${placemarks.first.subAdministrativeArea}"
                : "")
          : (placemarks.first.subAdministrativeArea ?? "");
      address += address.isNotEmpty
          ? (placemarks.first.administrativeArea?.isNotEmpty == true
                ? ", ${placemarks.first.administrativeArea}"
                : "")
          : (placemarks.first.administrativeArea ?? "");
      address += address.isNotEmpty
          ? (placemarks.first.postalCode?.isNotEmpty == true
                ? ", ${placemarks.first.postalCode}"
                : "")
          : (placemarks.first.postalCode ?? "");

      addressController.text = address;
      setState(() {});
    }
  }

  Widget formsWidget() {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          spacing: 16,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            customTextField(
              context: context,
              label: 'Address',
              icon: const Icon(
                Icons.location_on_outlined,
                color: AppColors.muted,
              ),
              controller: addressController,
              enable: false,
              currentFocus: addressFocusNode,
              nextFocus: flatNoFocusNode,
            ),
            customTextField(
              context: context,
              label: 'Flat No',
              icon: const Icon(Icons.bungalow_outlined, color: AppColors.muted),
              controller: flatNoController,
              currentFocus: flatNoFocusNode,
              nextFocus: areaFocusNode,
            ),
            customTextField(
              context: context,
              label: 'Area',
              icon: const Icon(Icons.location_on, color: AppColors.muted),
              controller: areaController,
              currentFocus: areaFocusNode,
              nextFocus: cityFocusNode,
            ),
            customTextField(
              context: context,
              label: 'City',
              icon: const Icon(
                Icons.location_city_outlined,
                color: AppColors.muted,
              ),
              controller: cityController,
              currentFocus: cityFocusNode,
              nextFocus: pinCodeFocusNode,
            ),
            customTextField(
              context: context,
              label: 'Pin Code',
              icon: const Icon(Icons.pin_drop, color: AppColors.muted),
              controller: pinCodeController,
              keyboardType: TextInputType.number,
              currentFocus: pinCodeFocusNode,
              maxCount: 6,
              isPinCode: true,
            ),
            const SizedBox(),
            BlocListener<AddressBloc, AddressState>(
              listener: (context, state) {
                if (state.status == AddressStatus.addressAddSuccess) {
                  Navigator.pop(context);
                } else if (state.status == AddressStatus.failure) {
                  customToast(text: "Something went wrong!");
                }
              },
              child: CustomButton(
                label: "Save",
                onPressed: () async {
                  if (formKey.currentState?.validate() == true) {
                    if (widget.index != null && widget.address != null) {
                      context.read<AddressBloc>().add(
                        EditAddress(widget.index!, addressController.text),
                      );
                    } else {
                      context.read<AddressBloc>().add(
                        AddAddress(addressController.text),
                      );
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

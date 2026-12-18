import 'dart:developer';

import 'package:bloc_examples/address/bloc/address_event.dart';
import 'package:bloc_examples/address/bloc/address_state.dart';
import 'package:bloc_examples/address/data/address_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final AddressServices services = AddressServices();

  AddressBloc() : super(AddressState()) {
    on<FetchAddress>(_fetchAddress);
    on<AddAddress>(_addAddress);
    on<EditAddress>(_editAddress);
    on<DeleteAddress>(_deleteAddress);
  }

  Future<void> _fetchAddress(
    FetchAddress event,
    Emitter<AddressState> emit,
  ) async {
    try {
      List<String> addresses = await services.getAddress();

      emit(state.copyWith(status: AddressStatus.success, address: addresses));
      log('address ${addresses.length}');
    } catch (e) {
      log('getting error in address $e');
    }
  }

  Future<bool> _addAddress(AddAddress event, Emitter<AddressState> emit) async {
    try {
      List<String> addresses = await services.getAddress();

      String newAddress = event.newAddress;
      addresses.add(newAddress);
      services.setAddress(address: addresses);

      await services.setAddress(address: addresses);
      emit(
        state.copyWith(
          status: AddressStatus.addressAddSuccess,
          address: addresses,
        ),
      );
      return true;
    } catch (e) {
      log('getting error in add address $e');
      return false;
    }
  }

  Future<bool> _editAddress(
    EditAddress event,
    Emitter<AddressState> emit,
  ) async {
    try {
      List<String> addresses = await services.getAddress();

      String newAddress = event.address;
      addresses[event.index] = newAddress;
      services.setAddress(address: addresses);

      await services.setAddress(address: addresses);
      emit(
        state.copyWith(
          status: AddressStatus.addressAddSuccess,
          address: addresses,
        ),
      );
      return true;
    } catch (e) {
      log('getting error in edit address $e');
      return false;
    }
  }

  Future<bool> _deleteAddress(
    DeleteAddress event,
    Emitter<AddressState> emit,
  ) async {
    try {
      List<String> addresses = await services.getAddress();

      String newAddress = event.address;
      addresses.remove(newAddress);
      services.setAddress(address: addresses);

      await services.setAddress(address: addresses);
      emit(
        state.copyWith(
          status: AddressStatus.addressAddSuccess,
          address: addresses,
        ),
      );
      return true;
    } catch (e) {
      log('getting error in delete address $e');
      return false;
    }
  }
}

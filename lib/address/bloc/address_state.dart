enum AddressStatus { initial, addressAddSuccess, loading, success, failure }

class AddressState {
  final AddressStatus status;
  final List<String> address;

  AddressState({this.status = AddressStatus.initial, this.address = const []});

  AddressState copyWith({AddressStatus? status, List<String>? address}) {
    return AddressState(
      status: status ?? this.status,
      address: address ?? this.address,
    );
  }
}

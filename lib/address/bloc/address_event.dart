abstract class AddressEvent {}

class FetchAddress extends AddressEvent {}

class AddAddress extends AddressEvent {
  final String newAddress;

  AddAddress(this.newAddress);
}

class EditAddress extends AddressEvent {
  final int index;
  final String address;

  EditAddress(this.index, this.address);
}

class DeleteAddress extends AddressEvent {
  final String address;

  DeleteAddress(this.address);
}

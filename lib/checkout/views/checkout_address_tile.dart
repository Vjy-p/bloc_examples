import 'package:bloc_examples/address/views/address_screen.dart';
import 'package:bloc_examples/checkout/views/section_tile.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:flutter/material.dart';

class CheckoutAddressTile extends StatelessWidget {
  const CheckoutAddressTile({super.key, required this.address});
  final List<String> address;

  @override
  Widget build(BuildContext context) {
    return address.isEmpty
        ? CustomButton(
            onPressed: () {
              Navigator.of(context).push(
                (MaterialPageRoute(builder: (_) => const AddressScreen())),
              );
            },
            label: "Add Address",
          )
        : SectionTile(
            title: 'DELIVERY ADDRESS',
            icon: Icons.location_on_outlined,
            text: address.first,
            widget: Align(
              alignment: AlignmentGeometry.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    (MaterialPageRoute(builder: (_) => const AddressScreen())),
                  );
                },
                label: const Text("Change", style: TextStyle(fontSize: 11)),
                icon: const Icon(Icons.add_location_alt_outlined, size: 14),
              ),
            ),
          );
  }
}

import 'package:bloc_examples/address/bloc/address_bloc.dart';
import 'package:bloc_examples/address/bloc/address_event.dart';
import 'package:bloc_examples/address/bloc/address_state.dart';
import 'package:bloc_examples/address/views/add_address_screen.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_text.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AddressBloc>().add(FetchAddress());
  }

  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      title: 'Address',
      bottomNavigationBar: BottomAppBar(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: CustomButton(
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AddAddressScreen()));
          },
          label: 'Add Address',
        ),
      ),
      child: BlocBuilder<AddressBloc, AddressState>(
        builder: (context, state) {
          return ListView.builder(
            itemCount: state.address.length,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemBuilder: (context, index) {
              return GlassCard(
                child: Container(
                  // decoration: BoxDecoration(
                  //   color: kCardColor,
                  //   borderRadius: BorderRadius.circular(12),
                  //   border: Border.all(color: kBgColor),
                  // ),
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Column(
                    spacing: 2,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      customText(
                        text: state.address[index],
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      Row(
                        spacing: 12,
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          MaterialButton(
                            minWidth: 20,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.comfortable,
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AddAddressScreen(
                                    index: index,
                                    address: state.address[index],
                                  ),
                                ),
                              );
                            },
                            child: const Icon(Icons.edit_location_alt, size: 20),
                          ),
                          MaterialButton(
                            minWidth: 20,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.only(right: 20),
                            visualDensity: VisualDensity.comfortable,
                            onPressed: () {
                              context.read<AddressBloc>().add(
                                DeleteAddress(state.address[index]),
                              );
                            },
                            child: const Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

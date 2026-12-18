import 'package:bloc_examples/categories/views/category_screen.dart';
import 'package:bloc_examples/products/bloc/product_event.dart';
import 'package:bloc_examples/products/bloc/product_state.dart';
import 'package:bloc_examples/products/bloc/products_bloc.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_loading.dart';
import 'package:bloc_examples/utils/custom_text.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/section_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductsBloc>().add(FetchCategories());
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: SectionTitle(eyebrow: 'CATALOG', title: 'Neural categories'),
        ),
        SliverToBoxAdapter(
          child: BlocConsumer<ProductsBloc, ProductState>(
            listener: (context, state) {
              if (state.status == ProductStatus.categoryLoading) {
                customLoading();
              } else {
                stopLoading();
              }
            },
            builder: (context, state) {
              if (state.status == ProductStatus.failure) {
                return Center(
                  child: Column(
                    spacing: 20,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CustomText(
                        text: 'Something went wrong!',
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        color: AppColors.text,
                      ),
                      CustomButton(
                        label: 'Retry',
                        onPressed: () {
                          context.read<ProductsBloc>().add(FetchCategories());
                        },
                      ),
                    ],
                  ),
                );
              }

              return GridView.builder(
                itemCount: state.categories.length,
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  // mainAxisExtent: 50,
                  childAspectRatio: 1.6,
                ),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 50),
                itemBuilder: (context, index) {
                  return GlassCard(
                    child: MaterialButton(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(12),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CategoryScreen(
                              category: state.categories[index],
                            ),
                          ),
                        );
                      },
                      // color: AppColors.text.withValues(alpha: 0.6),
                      padding: EdgeInsets.zero,
                      child: Container(
                        alignment: AlignmentGeometry.center,
                        // decoration: BoxDecoration(
                        //   image: DecorationImage(
                        //     image: CachedNetworkImageProvider(
                        //       state.categories[index].url ?? "",
                        //     ),
                        //   ),
                        // ),
                        child: customText(
                          text: state.categories[index].name ?? '',
                          textAlign: TextAlign.center,
                          fontSize: 15,
                          // maxLines: 1,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

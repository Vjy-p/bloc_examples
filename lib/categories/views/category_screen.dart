import 'package:bloc_examples/cart/views/cart_screen.dart';
import 'package:bloc_examples/categories/views/horizontal_product_tile.dart';
import 'package:bloc_examples/products/bloc/product_event.dart';
import 'package:bloc_examples/products/bloc/product_state.dart';
import 'package:bloc_examples/products/bloc/products_bloc.dart';
import 'package:bloc_examples/products/models/category_model.dart';
import 'package:bloc_examples/utils/cuatom_button.dart';
import 'package:bloc_examples/utils/custom_loading.dart';
import 'package:bloc_examples/utils/custom_text.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paginated_list/paginated_list.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key, required this.category});
  final CategoryModel category;

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductsBloc>().add(FetchProductsByCategory(widget.category));
  }

  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      isSecondary: true,
      title: widget.category.name ?? "",
      actions: [
        IconButton(
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
          },
          icon: const Icon(Icons.shopping_basket_outlined, color: AppColors.muted),
        ),
      ],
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
                  customText(
                    text: "Something went wrong!",
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: AppColors.muted,
                  ),
                  CustomButton(
                    label: "Retry",
                    onPressed: () {
                      context.read<ProductsBloc>().add(
                        FetchProductsByCategory(widget.category),
                      );
                    },
                  ),
                ],
              ),
            );
          }

          if (state.categoryProducts.isEmpty) {
            return Center(
              child: Column(
                spacing: 20,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  customText(
                    text: "Coming Soon!",
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.cyan,
                  ),
                  customText(
                    text: "Untill explore other categories!",
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: AppColors.warning,
                  ),
                ],
              ),
            );
          }

          return PaginatedList(
            items: state.categoryProducts,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
            isLastPage: state.isLastCategoryProduct,
            isRecentSearch: false,
            loadingIndicator: const Padding(
              padding: EdgeInsetsGeometry.all(20),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            onLoadMore: (index) {
              context.read<ProductsBloc>().add(
                FetchProductsByCategory(widget.category),
              );
            },
            builder: (conxt, index) {
              if (index >= state.categoryProducts.length) {
                return const Center(child: CircularProgressIndicator());
              }
              final product = state.categoryProducts[index];

              return HorizontalProductTile(product: product);
            },
          );
        },
      ),
    );
  }
}

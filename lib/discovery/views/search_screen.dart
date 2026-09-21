import 'package:bloc_examples/categories/views/horizontal_product_tile.dart';
import 'package:bloc_examples/products/bloc/product_event.dart';
import 'package:bloc_examples/products/bloc/product_state.dart';
import 'package:bloc_examples/products/bloc/products_bloc.dart';
import 'package:bloc_examples/utils/custom_text_field.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paginated_list/paginated_list.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  TextEditingController searchController = TextEditingController();
  FocusNode searchFocus = FocusNode();

  @override
  void dispose() {
    searchController.dispose();
    searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsBloc, ProductState>(
      builder: (context, state) {
        return AuroraScaffold(
          isSecondary: true,
          titleWidget: customTextField(
            context: context,
            label: "Search products, brands and categories",
            icon: const Icon(Icons.search),
            controller: searchController,
            currentFocus: searchFocus,
            validate: false,
            onChanged: (v) {
              context.read<ProductsBloc>().add(
                SearchProducts(searchController.text),
              );
            },
            onFieldSubmitted: (v) {
              context.read<ProductsBloc>().add(
                SearchProducts(searchController.text),
              );
              fieldFocusChange(context: context, currentFocus: searchFocus);
            },
          ),
          child:
              state.status == ProductStatus.searchLoading &&
                  state.searchResults.isEmpty
              ? const Center(child: CircularProgressIndicator.adaptive())
              : state.status == ProductStatus.searchLoaded &&
                    searchController.text.isNotEmpty &&
                    state.searchResults.isEmpty
              ? const Center(
                  child: Text(
                    "Not Found!",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.muted,
                    ),
                  ),
                )
              : state.searchResults.isNotEmpty
              ? PaginatedList(
                  items: state.searchResults,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                  isLastPage: state.isLastSearchProduct,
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
                      SearchProducts(searchController.text),
                    );
                  },
                  builder: (conxt, index) {
                    if (index >= state.searchResults.length) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final product = state.searchResults[index];

                    return HorizontalProductTile(product: product);
                  },
                )
              : const SizedBox(),
        );
      },
    );
  }
}

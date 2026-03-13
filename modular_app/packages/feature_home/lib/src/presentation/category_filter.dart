import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_state.dart';

/// Extracted category filter — its own widget, independently testable.
class CategoryFilter extends StatelessWidget {
  const CategoryFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeBloc, HomeState, (List<String>, String)?>(
      selector: (state) => state is HomeLoaded
          ? (state.categories, state.selectedCategory)
          : null,
      builder: (context, data) {
        if (data == null) return const SizedBox.shrink();
        final (categories, selected) = data;

        return SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              return ChoiceChip(
                label: Text(category),
                selected: category == selected,
                onSelected: (_) =>
                    context.read<HomeBloc>().selectCategory(category),
              );
            },
          ),
        );
      },
    );
  }
}

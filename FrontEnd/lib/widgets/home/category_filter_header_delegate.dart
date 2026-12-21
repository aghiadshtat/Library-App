import 'package:flutter/material.dart';

class CategoryFilterHeaderDelegate extends SliverPersistentHeaderDelegate {
  const CategoryFilterHeaderDelegate({
    required this.child,
  });

  final Widget child;

  @override
  double get minExtent => 62;

  @override
  double get maxExtent => 62;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(CategoryFilterHeaderDelegate oldDelegate) {
    return oldDelegate.child != child;
  }
}
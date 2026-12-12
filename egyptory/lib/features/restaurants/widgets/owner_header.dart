import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

class OwnerHeader extends StatelessWidget {
  const OwnerHeader({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => PosterHeader(
    title: title,
    subtitle: subtitle,
    height: 156,
    titleSize: 42,
    art: PosterArtStyle.nile,
  );
}

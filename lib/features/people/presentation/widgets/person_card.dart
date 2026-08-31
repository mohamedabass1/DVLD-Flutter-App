import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../data/models/person_dto.dart';

class PersonCard extends StatelessWidget {
  final PersonDto person;
  final VoidCallback onTap;

  const PersonCard({super.key, required this.person, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: NetworkImageWidget(
          imagePath: person.imagePath,
          name: person.fullName,
          size: 46,
          heroTag: 'person-${person.personId}',
        ),
        title: Text(person.fullName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text('${person.nationalNo} · ${person.countryName}',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_left, color: AppColors.textTertiary),
      ),
    );
  }
}

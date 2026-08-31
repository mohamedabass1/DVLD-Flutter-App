import 'package:flutter/material.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/application_dto.dart';

class ApplicationCard extends StatelessWidget {
  final ApplicationDto application;
  final VoidCallback onTap;

  const ApplicationCard(
      {super.key, required this.application, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: NetworkImageWidget(
          imagePath: null,
          name: application.applicantName,
          size: 46,
          shape: BoxShape.rectangle,
        ),
        title: Text(application.applicantName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(
          '${application.licenseClassName} · ${DateFormatter.display(application.applicationDate)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: StatusBadge(
            label: application.status.labelAr, color: application.status.color),
      ),
    );
  }
}

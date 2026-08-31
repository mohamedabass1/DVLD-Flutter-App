import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/network_image_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../data/models/license_dto.dart';

class LicenseCard extends StatelessWidget {
  final LicenseDto license;
  final VoidCallback onTap;

  const LicenseCard({super.key, required this.license, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final expired = DateFormatter.isExpired(license.expirationDate);
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: NetworkImageWidget(
          imagePath: license.imagePath,
          name: license.driverName,
          size: 46,
          heroTag: 'license-${license.licenseId}',
        ),
        title: Text(license.driverName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text('${license.licenseClass} · رقم ${license.licenseNo}',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: StatusBadge(
          label: !license.isActive ? 'غير فعّالة' : (expired ? 'منتهية' : 'فعّالة'),
          color: !license.isActive || expired ? AppColors.error : AppColors.success,
        ),
      ),
    );
  }
}

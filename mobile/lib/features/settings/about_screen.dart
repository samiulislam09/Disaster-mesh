import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_info.dart';
import '../../core/widgets/common.dart';
import '../../mesh/protocol/constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget bullets(List<String> items) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final item in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 7, right: 10),
                      child: Icon(Icons.circle, size: 6),
                    ),
                    Expanded(child: Text(item, style: context.text.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.aboutTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(l.appName, style: context.text.headlineSmall),
          Text(
            l.aboutVersion(appVersion, dmpVersion),
            style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Text(l.aboutWhat, style: context.text.bodyLarge),
          const SizedBox(height: 12),
          InfoBanner(tone: BannerTone.critical, text: l.sosDisclaimer),
          SectionHeader(l.aboutLimitsTitle),
          bullets([
            l.aboutLimit1,
            l.aboutLimit2,
            l.aboutLimit3,
            l.aboutLimit4,
            l.aboutLimit5,
            l.aboutLimit6,
          ]),
          SectionHeader(l.aboutSecurityTitle),
          bullets([
            l.aboutSecurity1,
            l.aboutSecurity2,
            l.aboutSecurity3,
            l.aboutSecurity4,
            l.aboutSecurity5,
          ]),
          const SizedBox(height: 16),
          Text(l.aboutLicense, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}

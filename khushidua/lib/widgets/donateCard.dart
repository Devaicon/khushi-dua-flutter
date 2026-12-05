import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/colors.dart';
import '../constants/theme.dart';
import '../controllers/donationController.dart';
import '../controllers/userController.dart';
import '../views/donateScreen.dart';

/// The donation colour: warm, and distinct from every category and reminder
/// card so it never reads as part of the content around it.
const Color kDonateSeed = Color(0xFFE5737F);

const Set<String> _rtlLanguages = {'Arabic', 'Sindhi', 'Urdu'};

void openDonate() =>
    Get.to(() => const DonateScreen(), transition: Transition.downToUp);

/// The LearningSouls logo on a white disc, for the donate buttons: the disc
/// keeps its colours readable on the donation pink and in dark mode.
class LearningSoulsLogo extends StatelessWidget {
  const LearningSoulsLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.04),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Image.asset(
        'assets/images/learningSoulsLogo.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// The "Support LearningSouls" invitation shown on the home, search and
/// prayer screens.
///
/// [onDark] swaps the solid card for a translucent one, for screens such as
/// the prayer times that already sit on a strong colour.
class DonateCard extends StatelessWidget {
  const DonateCard({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: openDonate,
      borderRadius: AppRadius.cardAll,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpace.lg),
        decoration: onDark
            ? BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                borderRadius: AppRadius.cardAll,
              )
            : cardDecoration(kDonateSeed),
        child: Row(
          children: [
            const LearningSoulsLogo(size: 44),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: GetBuilder<DonationController>(
                builder: (donations) {
                  final language = Get.find<UserController>().selectedLanguage;
                  final settings = donations.settings;
                  // The app's locales are language names, not codes, so
                  // Flutter never turns right-to-left by itself.
                  return Directionality(
                    textDirection: _rtlLanguages.contains(language)
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.cardTitle[language] ??
                              "Support LearningSouls".tr,
                          style: const TextStyle(
                            color: AppText.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          settings.cardMessage[language] ??
                              "Your donation will keep this app ads free for everyone"
                                  .tr,
                          style: TextStyle(
                            color: AppText.onSurfaceMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.xs + 2,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: AppRadius.pillAll,
              ),
              child: Text(
                "Donate".tr,
                style: TextStyle(
                  color: onDark ? kBrandNavy : kDonateSeed.inkOnWhite,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows [child] only while the admin panel has [placement] switched on (see
/// DonationSettings.placements). Wraps the padding as well as the card, so a
/// hidden card leaves no gap; works in a sliver list too, with [hidden]
/// standing in.
class DonationPlacement extends StatelessWidget {
  const DonationPlacement({
    super.key,
    required this.placement,
    required this.child,
    this.hidden = const SizedBox.shrink(),
  });

  final String placement;
  final Widget child;
  final Widget hidden;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DonationController>(
      builder: (donations) =>
          donations.settings.shows(placement) ? child : hidden,
    );
  }
}

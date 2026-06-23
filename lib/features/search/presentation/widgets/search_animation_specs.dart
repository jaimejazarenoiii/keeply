import 'package:keeply/features/dashboard/presentation/widgets/dashboard_animation_specs.dart';

class SearchAnimationSpecs {
  static const pageEntryDuration = DashboardAnimationSpecs.skeletonTransition;
  static const pageEntryStagger = Duration(milliseconds: 40);
  static const resultStagger = DashboardAnimationSpecs.itemStagger;
  static const resultDuration = DashboardAnimationSpecs.skeletonTransition;
  static const switcherDuration = DashboardAnimationSpecs.skeletonTransition;
  static const chipDuration = Duration(milliseconds: 200);
}

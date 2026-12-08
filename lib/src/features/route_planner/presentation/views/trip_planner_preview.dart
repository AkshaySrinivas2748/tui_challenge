import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_mobility_hub/src/features/route_planner/presentation/views/trip_planner_view.dart';

import '../../../../core/theme/app_theme.dart';

@Preview(
  name: 'Connected Trip Planner - Light',
  group: 'TUI Mobility Hub',
  brightness: Brightness.light,
  size: Size(412, 915),
)
Widget connectedTripPlannerLightPreview() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.lightTheme,
  home: const TripPlannerScreen(),
);

@Preview(
  name: 'Connected Trip Planner - Dark',
  group: 'TUI Mobility Hub',
  brightness: Brightness.dark,
  size: Size(412, 915),
)
Widget connectedTripPlannerDarkPreview() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.darkTheme,
  home: const TripPlannerScreen(),
);

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'src/core/di/injector.dart';
import 'src/core/theme/app_theme.dart';
import 'src/features/destinations/presentation/cubit/destinations_cubit.dart';
import 'src/features/route_planner/presentation/cubit/route_planner_cubit.dart';
import 'src/features/server_health/presentation/views/health_gate_view.dart';

Future<void> main() async {
  await configureDependencies();
  runApp(const MobilityHubApp());
}

class MobilityHubApp extends StatelessWidget {
  const MobilityHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<DestinationsCubit>(
            create: (_) => getIt<DestinationsCubit>(),
          ),
          BlocProvider<RoutePlannerCubit>(
            create: (_) => getIt<RoutePlannerCubit>(),
          ),
        ],
        child: const HealthGatePage(),
      ),
    );
  }
}

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/features/destinations/presentation/cubit/destinations_cubit.dart';
import 'package:tui_mobility_hub/src/features/route_planner/presentation/cubit/route_planner_cubit.dart';
import 'package:tui_mobility_hub/src/features/route_planner/presentation/views/trip_planner_view.dart';
import 'package:tui_mobility_hub/src/features/server_health/presentation/cubit/health_cubit.dart';
import 'package:tui_mobility_hub/src/features/server_health/presentation/views/health_gate_view.dart';

class _MockDestinationsCubit extends MockCubit<DestinationsState>
    implements DestinationsCubit {}

class _MockRoutePlannerCubit extends MockCubit<RoutePlannerState>
    implements RoutePlannerCubit {}

class _MockHealthCubit extends MockCubit<HealthState> implements HealthCubit {}

void main() {
  final getIt = GetIt.instance;
  late _MockHealthCubit mockHealthCubit;
  late _MockDestinationsCubit mockDestinationsCubit;
  late _MockRoutePlannerCubit mockRoutePlannerCubit;

  setUp(() async {
    mockDestinationsCubit = _MockDestinationsCubit();
    mockRoutePlannerCubit = _MockRoutePlannerCubit();
    mockHealthCubit = _MockHealthCubit();

    getIt.registerLazySingleton<DestinationsCubit>(() => mockDestinationsCubit);
    getIt.registerLazySingleton<RoutePlannerCubit>(() => mockRoutePlannerCubit);
    getIt.registerFactory<HealthCubit>(() => mockHealthCubit);

    whenListen(
      mockDestinationsCubit,
      const Stream<DestinationsState>.empty(),
      initialState: const DestinationsState(),
    );
    whenListen(
      mockRoutePlannerCubit,
      const Stream<RoutePlannerState>.empty(),
      initialState: const RoutePlannerState(),
    );
    whenListen(
      mockHealthCubit,
      const Stream<HealthState>.empty(),
      initialState: const HealthState(status: HealthStatus.checking),
    );

    when(() => mockDestinationsCubit.state)
        .thenReturn(const DestinationsState());
    when(() => mockRoutePlannerCubit.state)
        .thenReturn(const RoutePlannerState());
    when(() => mockHealthCubit.state)
        .thenReturn(const HealthState(status: HealthStatus.checking));

    when(() => mockDestinationsCubit.loadCities()).thenAnswer((_) async {});
    when(() => mockRoutePlannerCubit.loadConnections())
        .thenAnswer((_) async {});
    when(() => mockHealthCubit.checkHealth()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget buildSubject() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<DestinationsCubit>.value(value: mockDestinationsCubit),
          BlocProvider<RoutePlannerCubit>.value(value: mockRoutePlannerCubit),
        ],
        child: const HealthGatePage(),
      ),
    );
  }

  testWidgets(
    'triggers checkHealth and shows CircularProgressIndicator while checking',
    (tester) async {
      await tester.pumpWidget(buildSubject());

      verify(() => mockHealthCubit.checkHealth()).called(1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    },
  );

  testWidgets(
    'shows unhealthy message and Retry button, then calls checkHealth on tap',
    (tester) async {
      whenListen(
        mockHealthCubit,
        Stream<HealthState>.value(
          const HealthState(status: HealthStatus.unhealthy),
        ),
        initialState: const HealthState(status: HealthStatus.unhealthy),
      );
      when(() => mockHealthCubit.state)
          .thenReturn(const HealthState(status: HealthStatus.unhealthy));

      await tester.pumpWidget(buildSubject());
      await tester.pump();

      expect(
        find.text('Unable to reach the mobility API server.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Retry'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      verify(() => mockHealthCubit.checkHealth()).called(2);
    },
  );

  testWidgets(
    'transitions to TripPlannerScreen when HealthCubit emits healthy',
    (tester) async {
      final controller = StreamController<HealthState>();
      addTearDown(controller.close);
      whenListen(
        mockHealthCubit,
        controller.stream,
        initialState: const HealthState(status: HealthStatus.checking),
      );
      when(() => mockHealthCubit.state)
          .thenReturn(const HealthState(status: HealthStatus.checking));

      await tester.pumpWidget(buildSubject());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      when(() => mockHealthCubit.state)
          .thenReturn(const HealthState(status: HealthStatus.healthy));
      controller.add(const HealthState(status: HealthStatus.healthy));
      await tester.pump();

      expect(find.byType(TripPlannerScreen), findsOneWidget);
      expect(
        find.text('Unable to reach the mobility API server.'),
        findsNothing,
      );
      verify(() => mockDestinationsCubit.loadCities()).called(2);
      verify(() => mockRoutePlannerCubit.loadConnections()).called(2);
    },
  );
}

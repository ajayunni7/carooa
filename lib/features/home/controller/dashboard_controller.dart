import 'dart:async';

import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
import 'package:caracess/features/home/data/model/dashboard_model.dart';
import 'package:caracess/features/home/data/service/dashboard_service.dart';
import 'package:caracess/shared/services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardState {
  final DashboardSections sections;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final DateTime? lastUpdated;
  final bool isAuthenticated;
  final bool hasSavedVehicles;

  const DashboardState({
    required this.sections,
    required this.isLoading,
    required this.isRefreshing,
    required this.errorMessage,
    required this.lastUpdated,
    required this.isAuthenticated,
    required this.hasSavedVehicles,
  });

  factory DashboardState.initial() => DashboardState(
        sections: const DashboardSections(
          dealsForYou: [],
          bestSellersTopRated: [],
          newProducts: [],
          bigSavings: [],
          picksForYou: [],
        ),
        isLoading: false,
        isRefreshing: false,
        errorMessage: null,
        lastUpdated: null,
        isAuthenticated: false,
        hasSavedVehicles: false,
      );

  DashboardState copyWith({
    DashboardSections? sections,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
    bool clearError = false,
    DateTime? lastUpdated,
    bool? isAuthenticated,
    bool? hasSavedVehicles,
  }) {
    return DashboardState(
      sections: sections ?? this.sections,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      hasSavedVehicles: hasSavedVehicles ?? this.hasSavedVehicles,
    );
  }
}

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return DashboardService(apiService.dio);
});

final dashboardControllerProvider =
    StateNotifierProvider<DashboardController, DashboardState>((ref) {
  final service = ref.watch(dashboardServiceProvider);
  return DashboardController(ref, service);
});

class DashboardController extends StateNotifier<DashboardState> {
  final Ref _ref;
  final DashboardService _service;
  Timer? _debounceTimer;

  DashboardController(this._ref, this._service)
      : super(DashboardState.initial());

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<void> loadDashboard({bool forceRefresh = false}) async {
    final authState = _ref.read(authProvider);

    if (state.isLoading && !forceRefresh) {
      return;
    }

    state = state.copyWith(
      isLoading: !forceRefresh,
      isRefreshing: forceRefresh,
      clearError: true,
      isAuthenticated: authState.isAuthenticated,
    );

    try {
      final sections = await _service.fetchDashboard();
      final hasSmartPicks =
          sections.picksForYou.isNotEmpty && authState.isAuthenticated;

      state = state.copyWith(
        sections: sections,
        isLoading: false,
        isRefreshing: false,
        lastUpdated: DateTime.now(),
        hasSavedVehicles: hasSmartPicks,
      );
    } on DashboardServiceException catch (error) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: error.message,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> refreshDashboard() async {
    await loadDashboard(forceRefresh: true);
  }

  void retryWithDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 600), () {
      loadDashboard(forceRefresh: true);
    });
  }
}

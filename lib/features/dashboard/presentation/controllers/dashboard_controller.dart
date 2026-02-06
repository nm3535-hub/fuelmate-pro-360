import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardState {
  final String mainModule;
  final String subModule;

  DashboardState({this.mainModule = "Dashboard", this.subModule = "Overview"});

  DashboardState copyWith({String? mainModule, String? subModule}) {
    return DashboardState(
      mainModule: mainModule ?? this.mainModule,
      subModule: subModule ?? this.subModule,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier() : super(DashboardState());

  void setMainModule(String module) {
    if (state.mainModule != module) {
      // Reset submodule to default when main module changes
      String defaultSub = "Overview";
      if (module == "Day Business") defaultSub = "Fuel Sales";
      if (module == "Reports") defaultSub = "Day Business Summary";
      
      state = state.copyWith(mainModule: module, subModule: defaultSub);
    }
  }

  void setSubModule(String module) {
    state = state.copyWith(subModule: module);
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});

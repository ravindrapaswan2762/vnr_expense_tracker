import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';

class BudgetCubit extends Cubit<double> {
  final SharedPreferences _prefs;

  BudgetCubit(this._prefs)
      : super(
          _prefs.getDouble(AppConstants.totalBudgetKey) ??
              AppConstants.defaultBudget,
        );

  Future<void> updateBudget(double amount) async {
    await _prefs.setDouble(AppConstants.totalBudgetKey, amount);
    emit(amount);
  }
}

import 'package:flutter/material.dart';
import 'package:sales_progress_report/riverpod/authentication_riverpod/login_riverpod/form_login_riverpod_state.dart';

abstract class InterfaceFormLoginRiverpod{
  Future<FormLoginRiverpodState> loginData({
    required String username, 
    required String password,
    required bool connection
  });
}

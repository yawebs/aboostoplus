import 'package:eafind/models/user_model.dart';
import 'package:eafind/utility/region.dart';
import 'package:flutter/material.dart';

class UsermodelProvider extends ChangeNotifier {
  UserModel? userModel;

  setUserModel(UserModel user) {
    userModel = user;
    currentUserState = user.state;
    notifyListeners();
  }

  UserModel? getUserModel() {
    return userModel;
  }

  clear() {
    userModel = null;
    currentUserState = null;
    notifyListeners();
  }
}

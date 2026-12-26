import 'package:flutter/foundation.dart';

import '../../../../data/repositories/garden_repository.dart';
import '../../../../domain/models/garden_tree.dart';

class MyGardenViewModel extends ChangeNotifier {
  MyGardenViewModel({required this._gardenRepository}) {
    _gardenRepository.addListener(_onChanged);
  }

  final GardenRepository _gardenRepository;

  List<GardenTree> get trees => _gardenRepository.trees;
  int get dueCount => _gardenRepository.todayTaskCount;

  void _onChanged() {
    notifyListeners();
  }

  Future<void> init() async {
    await _gardenRepository.load();
  }

  Future<void> markTaskDone(String treeId) async {
    await _gardenRepository.markTaskDone(treeId);
  }

  Future<void> deleteTree(String treeId) async {
    await _gardenRepository.removeTree(treeId);
  }

  @override
  void dispose() {
    _gardenRepository.removeListener(_onChanged);
    super.dispose();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../data/remote/show_remote_data_source.dart';
import '../../data/remote/watchlist_remote_data_source.dart';
import '../../data/repositories/show_repository.dart';
import '../../data/repositories/watchlist_repository.dart';
import '../../data/services/auth_service.dart';
import '../network/dio_client.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AuthService(), permanent: true);
    Get.put(ShowRepository(ShowRemoteDataSource(DioClient())), permanent: true);
    Get.put(WatchlistRepository(WatchlistRemoteDataSource(FirebaseFirestore.instance)), permanent: true);
  }
}

# tools/verify_app.py - fail-fast: semua file yang diimpor harus ada.
import os, sys
EXPECT = [
 "pubspec.yaml","lib/main.dart","lib/firebase_options.dart",
 "lib/app/core/bindings/initial_binding.dart","lib/app/core/constants/api_constants.dart",
 "lib/app/core/errors/failures.dart","lib/app/core/errors/error_mapper.dart",
 "lib/app/core/network/dio_client.dart","lib/app/core/theme/app_colors.dart",
 "lib/app/core/theme/app_theme.dart","lib/app/core/utils/validators.dart",
 "lib/app/core/utils/html_sanitizer.dart","lib/app/core/widgets/primary_button.dart",
 "lib/app/core/widgets/poster_image.dart","lib/app/core/widgets/state_views.dart",
 "lib/app/data/models/show_model.dart","lib/app/data/models/episode_model.dart",
 "lib/app/data/models/watchlist_item.dart","lib/app/data/remote/show_remote_data_source.dart",
 "lib/app/data/remote/watchlist_remote_data_source.dart","lib/app/data/repositories/show_repository.dart",
 "lib/app/data/repositories/watchlist_repository.dart","lib/app/data/services/auth_service.dart",
 "lib/app/modules/shell/shell_controller.dart","lib/app/modules/shell/shell_binding.dart",
 "lib/app/modules/shell/shell_view.dart","lib/app/modules/auth/auth_binding.dart",
 "lib/app/modules/auth/login_controller.dart","lib/app/modules/auth/login_view.dart",
 "lib/app/modules/auth/register_controller.dart","lib/app/modules/auth/register_view.dart",
 "lib/app/modules/home/home_controller.dart","lib/app/modules/home/home_view.dart",
 "lib/app/modules/detail/detail_binding.dart","lib/app/modules/detail/detail_controller.dart",
 "lib/app/modules/detail/detail_view.dart","lib/app/modules/watchlist/watchlist_binding.dart",
 "lib/app/modules/watchlist/watchlist_controller.dart","lib/app/modules/watchlist/watchlist_view.dart",
 "lib/app/routes/app_routes.dart","lib/app/routes/app_pages.dart","lib/app/routes/auth_middleware.dart",
]
missing = [p for p in EXPECT if not os.path.isfile(p) or os.path.getsize(p) == 0]
for p in EXPECT:
    print(("OK   " if p not in missing else "HILANG ") + p)
if missing:
    print("\nGAGAL: " + str(len(missing)) + " file belum ada/kosong.")
    if "lib/firebase_options.dart" in missing:
        print("-> Jalankan: flutterfire configure")
    sys.exit(1)

# The tracked placeholder resolves imports for static analysis, but must never
# be accepted as a Firebase-configured application. FlutterFire replaces it.
with open("lib/firebase_options.dart", encoding="utf-8") as f:
    firebase_options = f.read()
if "GENERATED FILE PLACEHOLDER" in firebase_options:
    print("\nGAGAL: Firebase Options masih placeholder.")
    print("-> Jalankan: dart pub global activate flutterfire_cli")
    print("-> Lalu: flutterfire configure")
    sys.exit(2)

print("\nLULUS: " + str(len(EXPECT)) + " file tersedia; Firebase Options bukan placeholder.")

#include <flutter_linux/flutter_linux.h>

extern "C" {

__attribute__((visibility("default"))) GType
flutter_secure_storage_linux_plugin_get_type() {
  return G_TYPE_OBJECT;
}

__attribute__((visibility("default"))) void
flutter_secure_storage_linux_plugin_register_with_registrar(
    FlPluginRegistrar* registrar) {
  // No-op stub used when libsecret-1-dev is not installed on the Linux host.
  // SecureTokenStorage falls back to SQLite encrypted/local session storage.
}

}

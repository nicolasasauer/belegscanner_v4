# receipt_bridge (Build-Hilfe)

Flutter-FFI-Plugin, das beim Android-Build die Rust-Brücke
[`crates/receipt-bridge`](../../crates/receipt-bridge) über
[cargokit](cargokit/) für alle ABIs baut und in die APK legt. Der Ordner
`cargokit/` stammt aus `flutter_rust_bridge_codegen integrate` (Version 2.13.0)
mit einer Anpassung in `gradle/plugin.gradle`: compileSdk wird auch im
Format `android-37.0` (AGP 9) gelesen.

Die Dart-Seite der Brücke erzeugt `flutter_rust_bridge_codegen generate`
(Konfiguration: `app/flutter_rust_bridge.yaml`) nach `app/lib/kern/rust/`.

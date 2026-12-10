# receipt_bridge (Build-Hilfe)

Flutter-FFI-Plugin, das beim Android-Build die Rust-Brücke
[`crates/receipt-bridge`](../../crates/receipt-bridge) über
[cargokit](cargokit/) für alle ABIs baut und in die APK legt. Der Ordner
`cargokit/` stammt unverändert aus `flutter_rust_bridge_codegen integrate`
(Version 2.13.0).

Die Dart-Seite der Brücke erzeugt `flutter_rust_bridge_codegen generate`
(Konfiguration: `app/flutter_rust_bridge.yaml`) nach `app/lib/kern/rust/`.

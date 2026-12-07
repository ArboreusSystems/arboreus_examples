# Arboreus.Systems Examples

[![ArboreusSystems on YouTube](https://shields.io)](https://www.youtube.com/@ArboreusSystems)
[![ArboreusSystems in Telegram](https://shields.io)](https://t.me/ArboreusSystems)

Production-oriented reference implementations and architectural examples maintained by [Arboreus Systems](https://arboreus.systems). Covers low-level systems programming, high-concurrency distributed backends (Erlang/OTP, Yaws), and native/cross-platform UI architectures.

Support writing new examples via [![Tribute](https://shields.io)](https://web.tribute.tg/d/VRE) or via [![Telegram](https://shields.io)](https://t.me/tribute/app?startapp=dVRE) or just give the star to this repository.

## Architecture & Directory Layout

```text
arboreus_examples/
├── c/               # Low-level C implementations
├── cmake/           # Modular CMake build definitions and toolchains
├── cpp/             # Modern C++ systems modules
├── erlang/          # Erlang/OTP applications and Yaws web server integrations
├── objective-c/     # Native Apple platform implementations
├── perl/            # System scripting and text/data processing
├── qt5/             # Qt 5 & QML cross-platform GUI modules
├── qt6/             # Qt 6 & QML cross-platform GUI modules
├── rust/            # Memory-safe systems components
├── swift/           # Native iOS/macOS applications
├── swiftui/         # Declarative SwiftUI views and state patterns
├── INFO             # Repository metadata
└── readme.md        # Documentation
```

## Build & Execution

Clone the repository and navigate to the target stack directory:

```bash
git clone https://github.com
cd arboreus_examples
```

* **C / C++ (`cmake/`, `c/`, `cpp/`):** Build via standard out-of-source CMake workflows (`cmake -B build && cmake --build build`).
* **Rust (`rust/`):** Build and execute via Cargo (`cargo build --release` / `cargo run`).
* **Erlang/OTP (`erlang/`):** Compile modules via `erlc` or `rebar3` depending on the subproject structure.
* **Qt5 / Qt6 (`qt5/`, `qt6/`):** Configure via `qmake` or CMake (`Qt5`/`Qt6` SDK required) or open directly in Qt Creator.
* **iOS / macOS (`objective-c/`, `swift/`, `swiftui/`):** Open the target `.xcodeproj` or `Package.swift` in Xcode.

## Licensing

Components in this repository are dual-scoped by directory under the following open-source licenses:

| Directories | License |
| :--- | :--- |
| `c/`, `cpp/`, `cmake/`, `erlang/`, `objective-c/`, `perl/`, `rust/`, `swift/`, `swiftui/` | **BSD License** |
| `qt5/`, `qt6/` | **LGPL v2 License** |

## References

* **Organization:** [arboreus.systems](https://arboreus.systems)
* **Video Walkthroughs:** [ArboreusSystems on Youtube](https://www.youtube.com/@ArboreusSystems)

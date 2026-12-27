// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "BlackSwanDevRClone",
    defaultLocalization: "en",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "BlackSwanDevRClone", targets: ["BlackSwanDevRClone"]),
        .library(name: "RCloneKit", targets: ["RCloneKit"])
    ],
    targets: [
        .target(name: "RCloneKit", path: "Sources/RCloneKit"),
        .executableTarget(
            name: "BlackSwanDevRClone",
            dependencies: ["RCloneKit"],
            path: "Sources/BlackSwanDevRClone",
            linkerSettings: [
                .linkedFramework("IOKit"),
                .linkedFramework("ServiceManagement"),
                .linkedFramework("CoreWLAN"),
                .linkedFramework("CoreLocation"),
                .linkedFramework("UserNotifications"),
                .linkedFramework("AppIntents")
            ]
        ),
        .testTarget(name: "RCloneKitTests", dependencies: ["RCloneKit"], path: "Tests/RCloneKitTests")
    ],
    swiftLanguageModes: [.v5]
)

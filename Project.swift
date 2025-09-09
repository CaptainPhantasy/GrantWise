import ProjectDescription

let project = Project(
    name: "GrantWise",
    organizationName: "LegacyAI",
    settings: .settings(
        base: [
            "PRODUCT_NAME": "GrantWise",
            "PRODUCT_BUNDLE_IDENTIFIER": "com.legacyai.grantwise",
            "DEVELOPMENT_TEAM": "48333NVTJ6",
            "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
            "SWIFT_VERSION": "5.9",
            "MARKETING_VERSION": "1.0",
            "CURRENT_PROJECT_VERSION": "1"
        ],
        configurations: [
            .debug(name: .debug),
            .release(name: .release)
        ]
    ),
    targets: [
        .target(
            name: "GrantWise",
            destinations: .iOS,
            product: .app,
            bundleId: "com.legacyai.grantwise",
            deploymentTargets: .iOS("17.0"),
            infoPlist: .extendingDefault(with: [
                "UILaunchScreen": [:],
                "UISupportedInterfaceOrientations": ["UIInterfaceOrientationPortrait"],
                "UIApplicationSceneManifest": [
                    "UIApplicationSupportsMultipleScenes": false,
                    "UISceneConfigurations": [
                        "UIWindowSceneSessionRoleApplication": [
                            [
                                "UISceneConfigurationName": "Default Configuration",
                                "UISceneDelegateClassName": "$(PRODUCT_MODULE_NAME).SceneDelegate"
                            ]
                        ]
                    ]
                ],
                "NSCameraUsageDescription": "GrantWise needs camera access to scan grant documents",
                "NSPhotoLibraryUsageDescription": "GrantWise needs photo library access to attach supporting documents",
                "NSUserTrackingUsageDescription": "This helps us improve GrantWise and provide personalized grant recommendations"
            ]),
            sources: [
                "GrantWiseApp.swift",
                "Core/**",
                "Features/**"
            ],
            resources: [
                .glob(pattern: "Resources/**", excluding: ["Resources/AppIcon.appiconset/Contents.json"]),
                .glob(pattern: "GoogleService-Info.plist")
            ],
            dependencies: [
                .external(name: "RevenueCat"),
                .external(name: "RevenueCatUI"),
                .external(name: "FirebaseAuth"),
                .external(name: "FirebaseFirestore"),
                .external(name: "FirebaseAnalytics"),
                .external(name: "FirebaseMessaging"),
                .external(name: "Nuke"),
                .external(name: "NukeUI")
            ]
        ),
        .target(
            name: "GrantWiseTests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "com.legacyai.grantwise.tests",
            sources: ["Tests/**"],
            dependencies: [
                .target(name: "GrantWise")
            ]
        )
    ],
    schemes: [
        .scheme(
            name: "GrantWise",
            shared: true,
            buildAction: .buildAction(targets: ["GrantWise"]),
            testAction: .targets(["GrantWiseTests"]),
            runAction: .runAction(executable: "GrantWise")
        )
    ]
)

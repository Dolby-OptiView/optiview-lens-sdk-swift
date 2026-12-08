import Foundation

#if canImport(UIKit)
    import UIKit
#endif

/// Where the report ran: platform, OS, device class. Detection is
/// deliberately basic — stated facts only, no fingerprinting. Keys and
/// rationale: docs/internals.md.
internal struct LensEnvironment {
    /// Platform token — the runtime that produced the report; always present.
    let p: String
    var os: String?
    var osv: String?
    var bn: String?
    var bv: String?
    var dc: String?
}

internal enum EnvironmentRuntime {
    /// The keys Lens stamps from the environment — reserved against integrator custom keys.
    static let environmentKeys = ["bn", "bv", "dc", "os", "osv", "p"]
    static let deviceClasses = (
        desktop: "desktop",
        mobile: "mobile",
        tablet: "tablet",
        tv: "tv"
    )

    /// Resolved once per process — none of it changes while the app lives.
    private static let detected: LensEnvironment = detect()

    static func current() -> LensEnvironment { override ?? detected }

    static func detect() -> LensEnvironment {
        // Lens ships for iOS and tvOS only; a Mac Catalyst build is os(iOS) and
        // lands on 'ios', as it should. The Mac only runs tests and the
        // scenario app, of this repo and of SDKs that use Lens; it reports
        // 'ios' rather than a platform token nobody agreed on. A release build
        // for any other platform refuses to compile.
        #if os(tvOS)
            var environment = LensEnvironment(p: "tvos")
        #elseif os(iOS) || os(macOS) || DEBUG
            var environment = LensEnvironment(p: "ios")
        #else
            #error("The Lens SDK supports iOS and tvOS only.")
        #endif
        #if canImport(UIKit)
            let (systemName, systemVersion, idiom) = readFixedDeviceValues {
                let device = UIDevice.current
                return (device.systemName, device.systemVersion, device.userInterfaceIdiom)
            }
            environment.os = systemName
            environment.osv = systemVersion
            switch idiom {
            case .phone: environment.dc = deviceClasses.mobile
            case .pad: environment.dc = deviceClasses.tablet
            case .tv: environment.dc = deviceClasses.tv
            default:
                if #available(iOS 14.0, tvOS 14.0, *), idiom == .mac {
                    environment.dc = deviceClasses.desktop
                }
            }
        #endif
        return environment
    }

    #if canImport(UIKit)
        /// UIKit makes all of `UIDevice` main-actor, but these values are fixed for
        /// the life of the process. They are read on the thread of the first
        /// report, which may hold Lens's locks: waiting there for the main queue
        /// could deadlock.
        private static func readFixedDeviceValues<T>(_ read: @MainActor () -> T) -> T {
            withoutActuallyEscaping(read) { read in unsafeBitCast(read, to: (() -> T).self)() }
        }
    #endif

    // --- Test seams — not part of the production path ---

    nonisolated(unsafe) static var override: LensEnvironment?
}

// EdgeProfile.swift
//
// Types that describe what each of the 4 trackpad edges does, and two
// shipped defaults: Media and Reading.
//
// Each edge is mapped to an EdgeAction. The active profile is stored in
// AppSettings and routed by AppDelegate on each EdgeDragEvent.

import Foundation

public enum TrackpadEdge: String, Sendable, CaseIterable {
    case top
    case bottom
    case left
    case right
}

public enum EdgeAction: String, Sendable, CaseIterable {
    case volume            // right edge in both profiles
    case brightness        // left edge in Media
    case mediaScrub        // not bound to an edge by default
    case scrollVertical    // left edge in Reading (replaces brightness)
    case scrollHorizontal  // not bound to an edge by default
    case tabSwitch         // bottom edge, browsers only: right = next, left = previous
    case trackSkip         // top edge: right = next, left = previous
    case disabled
}

public struct EdgeProfile: Sendable, Equatable {
    public var top: EdgeAction
    public var bottom: EdgeAction
    public var left: EdgeAction
    public var right: EdgeAction

    public init(top: EdgeAction, bottom: EdgeAction, left: EdgeAction, right: EdgeAction) {
        self.top = top
        self.bottom = bottom
        self.left = left
        self.right = right
    }

    public func action(for edge: TrackpadEdge) -> EdgeAction {
        switch edge {
        case .top:    return top
        case .bottom: return bottom
        case .left:   return left
        case .right:  return right
        }
    }

    /// Default media-consumption profile. The app ships with this as the
    /// fallback profile behind Auto. If you want the left edge to always
    /// scroll, pick the Reading profile.
    ///
    /// - Top:    next / previous track
    /// - Left:   brightness
    /// - Right:  volume
    /// - Bottom: next / previous browser tab
    public static let media = EdgeProfile(
        top: .trackSkip,
        bottom: .tabSwitch,
        left: .brightness,
        right: .volume
    )

    /// Accessibility-focused profile for reading zoomed content. The
    /// left edge swaps from brightness to vertical scroll, giving zoomed
    /// PDFs / Safari / macOS Accessibility Zoom a dedicated pan input.
    public static let reading = EdgeProfile(
        top: .trackSkip,
        bottom: .tabSwitch,
        left: .scrollVertical,
        right: .volume
    )
}

public enum EdgeProfilePreset: String, CaseIterable, Sendable {
    case auto
    case media
    case reading

    public var profile: EdgeProfile {
        switch self {
        case .auto:    return .media  // fallback; auto uses ContextDetector
        case .media:   return .media
        case .reading: return .reading
        }
    }

    /// Left-edge caption for the menu preview, one string per line. The
    /// other three edges do the same thing in every mode.
    public var leftEdgeLabel: [String] {
        switch self {
        case .auto:    return ["Brightness", "or scroll"]
        case .media:   return ["Brightness"]
        case .reading: return ["Scroll"]
        }
    }

    public var displayName: String {
        switch self {
        case .auto:    return "Auto"
        case .media:   return "Media"
        case .reading: return "Reading"
        }
    }
}

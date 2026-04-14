//
//  YouTubeEmbedView.swift
//  leanring-buddy
//
//  A lightweight WKWebView wrapper that plays a YouTube embed URL inline
//  inside a SwiftUI view. Used in the FL Studio level intro step so the
//  student can hear the reference track without leaving the panel.
//

import SwiftUI
import WebKit

struct YouTubeEmbedView: NSViewRepresentable {
    /// A YouTube embed URL of the form https://www.youtube.com/embed/VIDEO_ID
    /// Optional query params like ?autoplay=0&rel=0 are fine.
    let embedURL: String

    func makeNSView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        // On macOS, WKWebView plays media inline by default.
        // Requiring no user action means the play button works on first tap
        // without an extra permission prompt.
        configuration.mediaTypesRequiringUserActionForPlayback = []

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.setValue(false, forKey: "drawsBackground")
        webView.allowsMagnification = false
        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
        guard let url = URL(string: embedURL) else { return }
        let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
        webView.load(request)
    }
}

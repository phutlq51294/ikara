//
//  WebView.swift
//  IKara
//
//  Created by Phien on 24/11/25.
//

import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    let url: URL
    var contentInset: UIEdgeInsets = .zero

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.scrollView.contentInset = contentInset
        let request = URLRequest(url: url)
        webView.load(request)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // Optional: reload or update logic here
    }
}

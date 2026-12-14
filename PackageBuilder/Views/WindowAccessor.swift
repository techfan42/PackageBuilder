//
//  WindowAccessor.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/14/26.
//
//

import SwiftUI
import AppKit

struct WindowAccessor: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()

        DispatchQueue.main.async {
            if let window = view.window {
                window.delegate = WindowCloseCoordinator.shared
            }
        }

        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}

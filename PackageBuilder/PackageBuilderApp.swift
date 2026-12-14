//
//  PackageBuilderApp.swift
//  PackageBuilder
//
//  Created by Kevin Cranford on 12/11/26.
//
//

import SwiftUI

@main
struct PackageBuilderApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self)
    private var appDelegate
    
    var body: some Scene {
        Window("Package Builder", id: "main") {
            ContentView()
                .background {
                    WindowAccessor()
                }
        }
        
        Settings {
            SettingsView()
        }
    }
}

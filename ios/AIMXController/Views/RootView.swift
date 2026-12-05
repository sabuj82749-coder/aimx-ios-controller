import SwiftUI

/// Root container. The WebView is always mounted so the calculator disguise is
/// the very first thing shown on launch. The native connect screen only covers
/// the WebView after the calculator secret code has unlocked the panel.
struct RootView: View {
    @ObservedObject var viewModel: MainViewModel
    @ObservedObject private(set) var bridgeController: WebBridgeController

    var body: some View {
        ZStack {
            Color(red: 0.953, green: 0.973, blue: 1.0).ignoresSafeArea()

            // Always alive: calculator (default) or AIM-X panel.
            ControllerWebView(viewModel: viewModel, bridge: bridgeController)
                .ignoresSafeArea()

            if viewModel.currentScreen == .connecting {
                ConnectScreenView(viewModel: viewModel, bridge: bridgeController)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.30), value: viewModel.currentScreen)
        .onChange(of: viewModel.currentScreen) { screen in
            bridgeController.setConnectionStatus(viewModel.connectionState, ip: viewModel.pcIP)
            if screen == .controller {
                bridgeController.showController()
            }
        }
        .onAppear {
            bridgeController.injectSafeInsets(
                top: viewModel.safeAreaTop,
                bottom: viewModel.safeAreaBottom
            )
            bridgeController.setConnectionStatus(viewModel.connectionState, ip: viewModel.pcIP)
        }
    }
}

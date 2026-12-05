import SwiftUI

/// SwiftUI port of Android `NativeConnectPcScreen` (MainActivity.kt:1212).
struct ConnectScreenView: View {
    @ObservedObject var viewModel: MainViewModel
    @ObservedObject var bridge: WebBridgeController

    private let accent = Color(red: 0.145, green: 0.388, blue: 0.922)      // #2563EB
    private let accentDim = Color(red: 0.231, green: 0.510, blue: 0.965)   // #3B82F6
    private let accentViolet = Color(red: 0.024, green: 0.714, blue: 0.831) // #06B6D4
    private let glassSurface = Color.white
    private let hairline = Color(red: 0.886, green: 0.925, blue: 0.984)    // #E2ECFB
    private let textDim = Color(red: 0.392, green: 0.455, blue: 0.545)     // #64748B
    private let textStrong = Color(red: 0.059, green: 0.090, blue: 0.165)  // #0F172A
    private let accentRed = Color(red: 0.863, green: 0.149, blue: 0.149)   // #DC2626
    private let textFaint = Color(red: 0.580, green: 0.639, blue: 0.722)   // #94A3B8
    private let cardSoft = Color(red: 0.969, green: 0.980, blue: 1.0)      // #F7FAFF

    @State private var pulse = false
    @State private var manualIP: String = ""

    private var isActive: Bool {
        viewModel.isScanning || viewModel.connectionState == .connecting
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.969, green: 0.984, blue: 1.0),     // #F7FBFF
                    Color(red: 0.933, green: 0.961, blue: 1.0),     // #EEF5FF
                    Color(red: 0.953, green: 0.973, blue: 1.0)      // #F3F8FF
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Ambient blue glow, matching the Android connect screen.
            RadialGradient(
                colors: [accent.opacity(0.14), .clear],
                center: .top,
                startRadius: 0,
                endRadius: 420
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                // Header
                HStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [accent, accentDim, accentViolet],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)
                        .overlay(
                            Image(systemName: "scope")
                                .font(.system(size: 23, weight: .bold))
                                .foregroundColor(.white)
                        )
                        .shadow(color: accent.opacity(0.30), radius: 12, x: 0, y: 7)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 8) {
                            Text("AIM-X")
                                .font(.system(size: 21, weight: .heavy))
                                .tracking(2.5)
                                .foregroundColor(textStrong)
                            Text("SECURE")
                                .font(.system(size: 7, weight: .bold, design: .monospaced))
                                .tracking(1)
                                .foregroundColor(accent)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(accent.opacity(0.10))
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(accent.opacity(0.18), lineWidth: 1))
                        }
                        Text("v1.1 • BLUE SECURE BRIDGE")
                            .font(.system(size: 9, design: .monospaced))
                            .tracking(1)
                            .foregroundColor(textDim)
                    }

                    Spacer()

                    HStack(spacing: 6) {
                        Circle()
                            .fill(isActive ? accent : textFaint)
                            .frame(width: 6, height: 6)
                        Text(isActive ? "LIVE" : "IDLE")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(0.8)
                            .foregroundColor(isActive ? accent : textDim)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(isActive ? accent.opacity(0.10) : Color.white)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(isActive ? accent.opacity(0.22) : hairline, lineWidth: 1)
                    )
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 12)

                Spacer()

                // Central radar
                ZStack {
                    if isActive {
                        Circle()
                            .stroke(accent.opacity(0.18), lineWidth: 1)
                            .frame(width: 260, height: 260)
                            .scaleEffect(pulse ? 1.0 : 0.8)
                            .opacity(pulse ? 0.0 : 0.6)
                            .animation(.easeOut(duration: 2).repeatForever(autoreverses: false), value: pulse)

                        Circle()
                            .stroke(accent.opacity(0.10), lineWidth: 0.5)
                            .frame(width: 364, height: 364)
                            .scaleEffect(pulse ? 1.0 : 0.8)
                            .opacity(pulse ? 0.0 : 0.4)
                            .animation(.easeOut(duration: 2).repeatForever(autoreverses: false).delay(0.2), value: pulse)

                        RadarSweep(color: accent)
                            .frame(width: 260, height: 260)
                            .clipShape(Circle())
                    }

                    Circle()
                        .stroke(accent.opacity(0.15), lineWidth: 1)
                        .frame(width: 286, height: 286)
                    Circle()
                        .stroke(accent.opacity(0.08), lineWidth: 0.5)
                        .frame(width: 195, height: 195)

                    // Center glass box
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            isActive
                                ? LinearGradient(colors: [accent, accentViolet], startPoint: .topLeading, endPoint: .bottomTrailing)
                                : LinearGradient(colors: [.white.opacity(0.9), .white.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(
                                    isActive ? accent.opacity(0.8) : accent.opacity(0.25),
                                    lineWidth: 1
                                )
                        )
                        .frame(width: 90, height: 90)
                        .contentShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(
                            Group {
                                if isActive {
                                    HStack(spacing: 5) {
                                        Dot(color: .white, delay: 0)
                                        Dot(color: .white, delay: 0.15)
                                        Dot(color: .white, delay: 0.30)
                                    }
                                } else {
                                    VStack(spacing: 2) {
                                        Text("⚡")
                                            .font(.system(size: 28))
                                            .foregroundColor(accent)
                                        Text("SCAN")
                                            .font(.system(size: 8, design: .monospaced))
                                            .fontWeight(.bold)
                                            .tracking(1.5)
                                            .foregroundColor(accent)
                                    }
                                }
                            }
                        )
                        .onTapGesture {
                            if !isActive { viewModel.runLanDiscovery() }
                        }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onAppear {
                    pulse = true
                }

                Spacer()

                // Status card
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Rectangle()
                            .fill(LinearGradient(colors: [.clear, accent.opacity(0.35)], startPoint: .leading, endPoint: .trailing))
                            .frame(height: 1)
                        Text(isActive ? "SCANNING..." : "OFFLINE")
                            .font(.system(size: 11, design: .monospaced))
                            .fontWeight(.bold)
                            .tracking(2)
                            .foregroundColor(isActive ? accent : textFaint)
                        Rectangle()
                            .fill(LinearGradient(colors: [accent.opacity(0.35), .clear], startPoint: .leading, endPoint: .trailing))
                            .frame(height: 1)
                    }

                    if viewModel.discoveredPCs.isEmpty {
                        diagnosticsCard
                    } else {
                        foundDevicesCard
                    }

                    // Manual IP connection — always available, matching Android.
                    VStack(spacing: 10) {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(accent)
                                .frame(width: 6, height: 6)
                            Text("MANUAL CONNECTION")
                                .font(.system(size: 10, design: .monospaced))
                                .fontWeight(.bold)
                                .tracking(1.2)
                                .foregroundColor(textStrong)
                            Spacer()
                            Text("PORT 1212")
                                .font(.system(size: 9, design: .monospaced))
                                .tracking(1)
                                .foregroundColor(textFaint)
                        }
                        Divider().background(hairline)
                        HStack(spacing: 10) {
                            TextField("192.168.1.100", text: $manualIP)
                                .font(.system(size: 13, design: .monospaced))
                                .keyboardType(.numbersAndPunctuation)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .padding(.horizontal, 14)
                                .frame(height: 52)
                                .background(cardSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(hairline, lineWidth: 1)
                                )
                            Button(action: {
                                let trimmed = manualIP.trimmingCharacters(in: .whitespacesAndNewlines)
                                guard !trimmed.isEmpty else { return }
                                viewModel.setPcIp(trimmed)
                                viewModel.toggleConnection()
                            }) {
                                Text("CONNECT")
                                    .font(.system(size: 12, design: .monospaced))
                                    .fontWeight(.bold)
                                    .tracking(1.5)
                                    .foregroundColor(.white)
                                    .frame(height: 52)
                                    .padding(.horizontal, 18)
                                    .background(
                                        LinearGradient(colors: [accent, accentDim], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                            .disabled(manualIP.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                        Text("Type the IPv4 address shown by the PC controller app.")
                            .font(.system(size: 11))
                            .foregroundColor(textDim)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .background(glassSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(hairline, lineWidth: 1))

                    if !isActive {
                        Button(action: { viewModel.runLanDiscovery() }) {
                            Text("RETRY SCAN")
                                .font(.system(size: 12, design: .monospaced))
                                .fontWeight(.bold)
                                .tracking(2)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    LinearGradient(colors: [accent, accentDim], startPoint: .leading, endPoint: .trailing)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                    }

                    Button(action: {
                        viewModel.cancelScanning()
                        #if canImport(UIKit)
                        UIApplication.shared.perform(#selector(NSXPCConnection.suspend))
                        #endif
                    }) {
                        Text("EXIT")
                            .font(.system(size: 11, design: .monospaced))
                            .fontWeight(.bold)
                            .tracking(2)
                            .foregroundColor(textDim)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
        }
        .onAppear {
            viewModel.autoConnect()
        }
        .onChange(of: viewModel.discoveredPCs) { discovered in
            if !discovered.isEmpty && viewModel.connectionState == .disconnected {
                viewModel.setPcIp(discovered[0])
                viewModel.toggleConnection()
            }
        }
    }

    private var diagnosticsCard: some View {
        VStack(spacing: 10) {
            HStack {
                Circle()
                    .fill(isActive ? accent.opacity(0.9) : accent.opacity(0.25))
                    .frame(width: 6, height: 6)
                Text("CONNECTION DIAGNOSTICS")
                    .font(.system(size: 10, design: .monospaced))
                    .fontWeight(.bold)
                    .tracking(1.5)
                    .foregroundColor(textStrong.opacity(0.9))
                Spacer()
            }
            Divider().background(hairline)
            HStack {
                Text("CHEAT STATUS")
                    .foregroundColor(textDim)
                Spacer()
                Text(isActive ? "SCANNING" : "NOT RUNNING")
                    .foregroundColor(isActive ? accent : accentRed)
            }
            .font(.system(size: 10, design: .monospaced))
            Divider().background(hairline)
            Text(isActive
                 ? "Scanning network..."
                 : "Check: same Wi-Fi, and iOS Settings > Privacy > Local Network allows AIM-X Controller. Or type your PC IP above.")
                .font(.system(size: 10))
                .foregroundColor(textDim)
                .lineSpacing(5)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(glassSurface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(hairline, lineWidth: 1))
    }

    private var foundDevicesCard: some View {
        VStack(spacing: 8) {
            HStack {
                Text("CHEAT DETECTED")
                    .font(.system(size: 10, design: .monospaced))
                    .fontWeight(.bold)
                    .tracking(1.5)
                    .foregroundColor(accent)
                Spacer()
            }
            Divider().background(hairline)
            ForEach(Array(viewModel.discoveredPCs.enumerated()), id: \.offset) { index, ip in
                Button(action: {
                    viewModel.setPcIp(ip)
                    viewModel.toggleConnection()
                }) {
                    HStack {
                        Text("PC \(index + 1)")
                            .font(.system(size: 12, design: .monospaced))
                            .fontWeight(.bold)
                            .foregroundColor(textStrong)
                        Spacer()
                        Text(ip)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(accent)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(accent.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(accent.opacity(0.25), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(glassSurface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(hairline, lineWidth: 1))
    }
}

private struct Dot: View {
    let color: Color
    let delay: Double
    @State private var dim = false

    var body: some View {
        Circle()
            .fill(color.opacity(dim ? 0.2 : 1.0))
            .frame(width: 6, height: 6)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true).delay(delay)) {
                    dim.toggle()
                }
            }
    }
}

private struct RadarSweep: View {
    let color: Color
    @State private var angle: Double = 0

    var body: some View {
        GeometryReader { geometry in
            AngularGradient(
                gradient: Gradient(colors: [.clear, color.opacity(0.05), color.opacity(0.30), .clear]),
                center: .center,
                startAngle: .degrees(angle),
                endAngle: .degrees(angle + 90)
            )
            .frame(width: geometry.size.width, height: geometry.size.height)
            .allowsHitTesting(false)
        }
        .onAppear {
            withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                angle = 360
            }
        }
    }
}
import SwiftUI

struct ContentView: View {
    @ObservedObject private var engine = ClickEngine.shared
    @ObservedObject private var hotkeys = HotkeyManager.shared
    @ObservedObject private var permissions = PermissionsManager.shared
    
    // Neon Accent Color
    let neonBlue = Color(red: 0.0, green: 0.8, blue: 1.0)
    
    var body: some View {
        ZStack {
            // Background effect
            VisualEffectView(material: .sidebar, blendingMode: .behindWindow)
                .ignoresSafeArea()
            
            // Subtle glowing gradient background for "Tahoe" vibe
            LinearGradient(colors: [
                neonBlue.opacity(engine.isRunning ? 0.2 : 0.05),
                Color.purple.opacity(engine.isRunning ? 0.1 : 0.02)
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 1.0), value: engine.isRunning)
            
            if !permissions.isTrusted {
                VStack(spacing: 20) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 60))
                        .foregroundColor(.red)
                    Text("Accessibility Permission Required")
                        .font(.title2.bold())
                    Text("TahoeClicker needs accessibility access to simulate mouse clicks.")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    
                    Button("Open System Settings") {
                        permissions.checkPermissions(prompt: true)
                        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
                        NSWorkspace.shared.open(url)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    
                    Button("Check Again") {
                        permissions.checkPermissions()
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(neonBlue)
                }
                .padding(40)
            } else {
                mainInterface
            }
        }
        .frame(width: 450, height: 550)
        .onAppear {
            hotkeys.onToggle = {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    engine.toggle()
                }
            }
        }
    }
    
    var mainInterface: some View {
        VStack(spacing: 24) {
            // Header
            HStack {
                Text("TahoeClicker")
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.primary, neonBlue], startPoint: .leading, endPoint: .trailing)
                    )
                Spacer()
                
                // Active status indicator
                Circle()
                    .fill(engine.isRunning ? Color.green : Color.gray.opacity(0.5))
                    .frame(width: 12, height: 12)
                    .shadow(color: engine.isRunning ? Color.green : .clear, radius: 5)
            }
            
            // CPS Slider Panel
            glassPanel {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Clicks Per Second")
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.1f", engine.cps))
                            .font(.system(.title3, design: .monospaced).bold())
                            .foregroundColor(neonBlue)
                    }
                    
                    Slider(value: $engine.cps, in: 1...500, step: 1)
                        .accentColor(neonBlue)
                }
            }
            
            // Settings Grid
            HStack(spacing: 16) {
                glassPanel {
                    VStack(alignment: .leading, spacing: 16) {
                        Picker("Button", selection: $engine.button) {
                            Text("Left").tag(ClickButton.left)
                            Text("Right").tag(ClickButton.right)
                        }
                        
                        Picker("Type", selection: $engine.type) {
                            Text("Single").tag(ClickType.single)
                            Text("Double").tag(ClickType.double)
                            Text("Hold").tag(ClickType.hold)
                        }
                    }
                }
                
                glassPanel {
                    VStack(alignment: .leading, spacing: 16) {
                        Toggle("Humanized", isOn: $engine.humanized)
                            .toggleStyle(SwitchToggleStyle(tint: neonBlue))
                        
                        HStack {
                            Text("Hotkey")
                            Spacer()
                            Text(hotkeys.currentHotkeyName)
                                .font(.system(.subheadline, design: .monospaced))
                                .padding(6)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(6)
                        }
                    }
                }
            }
            
            // Statistics Panel
            glassPanel {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Active CPS")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(String(format: "%.1f", engine.activeCps))
                            .font(.system(.title, design: .monospaced).bold())
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("Total Clicks")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text("\(engine.totalClicksSession)")
                            .font(.system(.title, design: .monospaced).bold())
                    }
                }
            }
            
            Spacer()
            
            // Start/Stop Button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    engine.toggle()
                }
            }) {
                Text(engine.isRunning ? "STOP" : "START")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(engine.isRunning ? Color.red : neonBlue)
                            .shadow(color: (engine.isRunning ? Color.red : neonBlue).opacity(0.5), radius: 10, x: 0, y: 5)
                    )
            }
            .buttonStyle(.plain)
            .scaleEffect(engine.isRunning ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: engine.isRunning)
        }
        .padding(24)
    }
    
    // Helper view for glass panels
    func glassPanel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.primary.opacity(0.05))
                    .background(VisualEffectView(material: .popover, blendingMode: .withinWindow).cornerRadius(16))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
}

// Ensure Pickers look okay
extension Picker {
    func tahoeStyle() -> some View {
        self.pickerStyle(MenuPickerStyle())
    }
}

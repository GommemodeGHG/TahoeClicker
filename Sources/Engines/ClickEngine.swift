import Cocoa
import CoreGraphics

enum ClickButton {
    case left
    case right
}

enum ClickType {
    case single
    case double
    case hold
}

class ClickEngine: ObservableObject {
    static let shared = ClickEngine()
    
    @Published var isRunning: Bool = false
    @Published var cps: Double = 10.0
    @Published var humanized: Bool = false
    @Published var button: ClickButton = .left
    @Published var type: ClickType = .single
    
    @Published var totalClicksSession: Int = 0
    @Published var activeCps: Double = 0.0
    
    private var clickTask: Task<Void, Never>?
    
    // For calculating active CPS
    private var recentClicks: [Date] = []
    
    func toggle() {
        if isRunning {
            stop()
        } else {
            start()
        }
    }
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        recentClicks.removeAll()
        activeCps = 0.0
        
        clickTask = Task.detached(priority: .userInitiated) { [weak self] in
            guard let self = self else { return }
            
            while await self.isRunning {
                let startOfClick = Date()
                let currentCps = await self.cps
                let isHumanized = await self.humanized
                let btn = await self.button
                let clickType = await self.type
                
                // Perform click
                self.performClick(button: btn, type: clickType)
                
                // Calculate next interval
                var intervalSeconds = 1.0 / currentCps
                if isHumanized {
                    // Add +/- 15% random jitter
                    let jitter = Double.random(in: -0.15...0.15)
                    intervalSeconds = intervalSeconds * (1.0 + jitter)
                }
                
                // Track stats
                Task { @MainActor in
                    self.totalClicksSession += (clickType == .double ? 2 : 1)
                    self.recentClicks.append(Date())
                    self.recentClicks.removeAll(where: { $0.timeIntervalSinceNow < -1.0 })
                    self.activeCps = Double(self.recentClicks.count)
                }
                
                let elapsed = Date().timeIntervalSince(startOfClick)
                let remainingSleep = max(0, intervalSeconds - elapsed)
                
                if remainingSleep > 0 {
                    // Use continuous clock for more accurate short sleeps
                    try? await Task.sleep(nanoseconds: UInt64(remainingSleep * 1_000_000_000))
                }
            }
        }
    }
    
    func stop() {
        guard isRunning else { return }
        isRunning = false
        clickTask?.cancel()
        clickTask = nil
        DispatchQueue.main.async {
            self.activeCps = 0.0
        }
    }
    
    private func performClick(button: ClickButton, type: ClickType) {
        guard let currentPos = CGEvent(source: nil)?.location else { return }
        
        let downType: CGEventType
        let upType: CGEventType
        let mouseButton: CGMouseButton
        
        switch button {
        case .left:
            downType = .leftMouseDown
            upType = .leftMouseUp
            mouseButton = .left
        case .right:
            downType = .rightMouseDown
            upType = .rightMouseUp
            mouseButton = .right
        }
        
        let source = CGEventSource(stateID: .hidSystemState)
        
        func sendClick() {
            let downEvent = CGEvent(mouseEventSource: source, mouseType: downType, mouseCursorPosition: currentPos, mouseButton: mouseButton)
            let upEvent = CGEvent(mouseEventSource: source, mouseType: upType, mouseCursorPosition: currentPos, mouseButton: mouseButton)
            
            downEvent?.post(tap: .cghidEventTap)
            if type != .hold {
                // Sleep tiny amount between down and up for realism (e.g. 5ms)
                Thread.sleep(forTimeInterval: 0.005)
                upEvent?.post(tap: .cghidEventTap)
            }
        }
        
        switch type {
        case .single, .hold:
            sendClick()
        case .double:
            sendClick()
            Thread.sleep(forTimeInterval: 0.05) // delay between the two clicks of a double click
            sendClick()
        }
    }
}

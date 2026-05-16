import Cocoa
import ApplicationServices

class PermissionsManager: ObservableObject {
    static let shared = PermissionsManager()
    
    @Published var isTrusted: Bool = false
    private var timer: Timer?
    
    init() {
        checkPermissions()
        startPolling()
    }
    
    func startPolling() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let trusted = AXIsProcessTrusted()
            if trusted != self.isTrusted {
                DispatchQueue.main.async {
                    self.isTrusted = trusted
                }
            }
        }
    }
    
    deinit {
        timer?.invalidate()
    }
    
    @discardableResult
    func checkPermissions(prompt: Bool = false) -> Bool {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt]
        let trusted = AXIsProcessTrustedWithOptions(options)
        
        DispatchQueue.main.async {
            self.isTrusted = trusted
        }
        
        return trusted
    }
}

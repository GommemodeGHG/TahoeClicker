import Cocoa
import Carbon

class HotkeyManager: ObservableObject {
    static let shared = HotkeyManager()
    
    @Published var currentHotkeyName: String = "F8"
    
    var onToggle: (() -> Void)?
    
    private var hotKeyRef: EventHotKeyRef?
    
    init() {
        setupCarbonHotkey()
    }
    
    func setupCarbonHotkey() {
        var hotKeyID = EventHotKeyID()
        hotKeyID.signature = OSType(fourCharCode: "THOE")
        hotKeyID.id = 1
        
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        
        let ptr = Unmanaged.passUnretained(self).toOpaque()
        
        let handler: EventHandlerUPP = { (nextHandler, theEvent, userData) -> OSStatus in
            if let userData = userData {
                let mySelf = Unmanaged<HotkeyManager>.fromOpaque(userData).takeUnretainedValue()
                DispatchQueue.main.async {
                    mySelf.onToggle?()
                }
            }
            return noErr
        }
        
        InstallEventHandler(GetApplicationEventTarget(), handler, 1, &eventType, ptr, nil)
        
        // Register F8 (key code 100) with no modifiers (0)
        RegisterEventHotKey(UInt32(100), UInt32(0), hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
    }
}

extension OSType {
    init(fourCharCode: String) {
        var result: OSType = 0
        if let data = fourCharCode.data(using: .macOSRoman) {
            data.withUnsafeBytes { ptr in
                let bytes = ptr.bindMemory(to: UInt8.self)
                result = OSType(bytes[0]) << 24 | OSType(bytes[1]) << 16 | OSType(bytes[2]) << 8 | OSType(bytes[3])
            }
        }
        self = result
    }
}

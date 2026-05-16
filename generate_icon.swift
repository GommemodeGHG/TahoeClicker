import Cocoa

let size: CGFloat = 1024
let rect = CGRect(x: 0, y: 0, width: size, height: size)
let image = NSImage(size: rect.size)

image.lockFocus()

// Draw background rounded rect
let path = NSBezierPath(roundedRect: rect, xRadius: 224, yRadius: 224)
let gradient = NSGradient(colors: [
    NSColor(red: 0.1, green: 0.1, blue: 0.2, alpha: 1.0),
    NSColor(red: 0.0, green: 0.8, blue: 1.0, alpha: 1.0)
])
gradient?.draw(in: path, angle: -45)

// Draw "T" for TahoeClicker
let text = "T" as NSString
let font = NSFont.systemFont(ofSize: 600, weight: .heavy)
let attributes: [NSAttributedString.Key: Any] = [
    .font: font,
    .foregroundColor: NSColor.white
]

let textSize = text.size(withAttributes: attributes)
let textRect = CGRect(
    x: (size - textSize.width) / 2,
    y: (size - textSize.height) / 2 - 50,
    width: textSize.width,
    height: textSize.height
)

text.draw(in: textRect, withAttributes: attributes)

image.unlockFocus()

guard let tiffData = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiffData),
      let pngData = bitmap.representation(using: .png, properties: [:]) else {
    print("Failed to generate image data")
    exit(1)
}

let url = URL(fileURLWithPath: "Sources/Assets/icon.png")
try? pngData.write(to: url)
print("Saved to Sources/Assets/icon.png")

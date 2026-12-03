// Tạo profile "Claude" cho macOS Terminal.app, dùng cùng bảng màu với terminal của VS Code.
// Cách dùng: swift make_profile.swift <output.terminal>
import AppKit

func color(_ hex: String) -> Data {
    var v: UInt64 = 0
    Scanner(string: hex.replacingOccurrences(of: "#", with: "")).scanHexInt64(&v)
    let c = NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255,
                    green: CGFloat((v >> 8) & 0xFF) / 255,
                    blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    return try! NSKeyedArchiver.archivedData(withRootObject: c, requiringSecureCoding: false)
}

let font = NSFont(name: "JetBrainsMono-Regular", size: 13) ?? NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)

let profile: [String: Any] = [
    "name": "Claude",
    "type": "Window Settings",
    "ProfileCurrentVersion": 2.07,
    "Font": try! NSKeyedArchiver.archivedData(withRootObject: font, requiringSecureCoding: false),
    "FontAntialias": true,
    "UseBoldFonts": true,
    "UseBrightBold": true,
    "BackgroundColor": color("#161616"),
    "TextColor": color("#e5c7a9"),
    "TextBoldColor": color("#f6f7ec"),
    "CursorColor": color("#f6f7ec"),
    "SelectionColor": color("#2E2E2E"),
    "ANSIBlackColor": color("#121418"),
    "ANSIRedColor": color("#c94234"),
    "ANSIGreenColor": color("#85c54c"),
    "ANSIYellowColor": color("#f5ae2e"),
    "ANSIBlueColor": color("#1398b9"),
    "ANSIMagentaColor": color("#d0633d"),
    "ANSICyanColor": color("#509552"),
    "ANSIWhiteColor": color("#e5c6aa"),
    "ANSIBrightBlackColor": color("#675f54"),
    "ANSIBrightRedColor": color("#d97757"),
    "ANSIBrightGreenColor": color("#98e036"),
    "ANSIBrightYellowColor": color("#e0d561"),
    "ANSIBrightBlueColor": color("#5fdaff"),
    "ANSIBrightMagentaColor": color("#ff9269"),
    "ANSIBrightCyanColor": color("#84f088"),
    "ANSIBrightWhiteColor": color("#f6f7ec"),
    "CursorType": 2,          // dạng thanh dọc, giống VS Code
    "CursorBlink": true,
    "columnCount": 120,
    "rowCount": 34,
    "shellExitAction": 1,
]

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Claude.terminal"
let data = try! PropertyListSerialization.data(fromPropertyList: profile, format: .xml, options: 0)
try! data.write(to: URL(fileURLWithPath: out))
print("Đã tạo \(out)")

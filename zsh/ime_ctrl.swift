import Carbon
import Foundation

let stateFile = "/tmp/nhatprx_prev_ime"
let abcID = "com.apple.keylayout.ABC"

func currentInputSourceID() -> String? {
    let cur = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
    guard let ptr = TISGetInputSourceProperty(cur, kTISPropertyInputSourceID) else { return nil }
    return Unmanaged<CFString>.fromOpaque(ptr).takeUnretainedValue() as String
}

func selectInputSource(id: String) {
    let props = [kTISPropertyInputSourceID as String: id] as CFDictionary
    if let list = TISCreateInputSourceList(props, false)?.takeRetainedValue() as? [TISInputSource], let src = list.first {
        TISSelectInputSource(src)
    }
}

let cmd = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "lock"

switch cmd {
case "enter":
    if !FileManager.default.fileExists(atPath: stateFile), let cur = currentInputSourceID() {
        try? cur.write(toFile: stateFile, atomically: true, encoding: .utf8)
    }
    if currentInputSourceID() != abcID {
        selectInputSource(id: abcID)
    }

case "lock":
    if currentInputSourceID() != abcID {
        selectInputSource(id: abcID)
    }

case "leave":
    if let prev = try? String(contentsOfFile: stateFile, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines), !prev.isEmpty {
        try? FileManager.default.removeItem(atPath: stateFile)
        if currentInputSourceID() != prev {
            selectInputSource(id: prev)
        }
    }

default:
    break
}

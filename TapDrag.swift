// Tap, then touch again and slide to drag. Lifting releases immediately.
import Cocoa

typealias Callback = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Double, Int32) -> Int32
typealias CreateList = @convention(c) () -> Unmanaged<CFArray>
typealias Register = @convention(c) (UnsafeMutableRawPointer, Callback) -> Void
typealias Start = @convention(c) (UnsafeMutableRawPointer, Int32) -> Void

let tapMaxTime = 0.25      // longest touch that counts as a tap (s)
let secondTouchGap = 0.30  // max pause between tap and second touch (s)
let moveThreshold: Float = 0.012  // movement needed to start a drag

var touching = false, armed = false, dragging = false
var startTime = 0.0, lastTapEnd = -10.0
var startX: Float = 0, startY: Float = 0, travel: Float = 0

func post(_ type: CGEventType) {
    guard let point = CGEvent(source: nil)?.location,
          let e = CGEvent(mouseEventSource: nil, mouseType: type,
                          mouseCursorPosition: point, mouseButton: .left) else { return }
    e.setIntegerValueField(.mouseEventClickState, value: 1)
    e.post(tap: .cghidEventTap)
}

func release() {
    if dragging { dragging = false; post(.leftMouseUp) }
    armed = false
}

func update(count: Int, x: Float, y: Float, time: Double) {
    if count == 1 {
        if !touching {
            touching = true
            startTime = time; startX = x; startY = y; travel = 0
            armed = time - lastTapEnd < secondTouchGap
        }
        travel = max(travel, hypot(x - startX, y - startY))
        if armed && !dragging && travel > moveThreshold {
            dragging = true
            post(.leftMouseDown)
        }
    } else if count == 0 {
        if touching && !dragging && travel <= moveThreshold && time - startTime < tapMaxTime {
            lastTapEnd = time
        }
        touching = false
        release()
    } else {
        release()          // two or more fingers: leave gestures alone
        travel = 1
        touching = true
    }
}

let callback: Callback = { _, data, n, time, _ in
    var count = 0
    var x: Float = 0, y: Float = 0
    if let data = data {
        for i in 0..<Int(n) {
            let t = data + i * 96   // size of one touch record
            let state = t.load(fromByteOffset: 20, as: Int32.self)
            if state == 3 || state == 4 {   // finger is on the surface
                count += 1
                x = t.load(fromByteOffset: 32, as: Float.self)
                y = t.load(fromByteOffset: 36, as: Float.self)
            }
        }
    }
    DispatchQueue.main.async { update(count: count, x: x, y: y, time: time) }
    return 0
}

let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
if !AXIsProcessTrustedWithOptions(options) {
    print("Allow Terminal in System Settings > Privacy & Security > Accessibility, then run again.")
    exit(1)
}

// While dragging, turn pointer movement into drag movement.
var eventTap: CFMachPort?
eventTap = CGEvent.tapCreate(tap: .cghidEventTap, place: .headInsertEventTap, options: .defaultTap,
    eventsOfInterest: CGEventMask(1 << CGEventType.mouseMoved.rawValue),
    callback: { _, type, event, _ in
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
        } else if dragging {
            event.type = .leftMouseDragged
        }
        return Unmanaged.passUnretained(event)
    }, userInfo: nil)
guard let tap = eventTap else { print("Could not create event tap."); exit(1) }
CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)

guard let lib = dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_NOW),
      let a = dlsym(lib, "MTDeviceCreateList"),
      let b = dlsym(lib, "MTRegisterContactFrameCallback"),
      let c = dlsym(lib, "MTDeviceStart") else { print("Trackpad framework not available."); exit(1) }

let devices = unsafeBitCast(a, to: CreateList.self)().takeRetainedValue()
for i in 0..<CFArrayGetCount(devices) {
    let device = UnsafeMutableRawPointer(mutating: CFArrayGetValueAtIndex(devices, i)!)
    unsafeBitCast(b, to: Register.self)(device, callback)
    unsafeBitCast(c, to: Start.self)(device, 0)
}
print("TapDrag is running. Press Control-C to quit.")
CFRunLoopRun()

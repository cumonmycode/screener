// Diagnostic only. No network listener or synthesized input.
import AppKit
import CoreHID

@main
struct TouchProbe: HIDVirtualDeviceDelegate {
    // A touch screen with five parallel finger collections. Each contact has
    // a tip switch, a contact ID and absolute 16-bit X/Y positions (0...32767).
    static var descriptor: Data {
        var bytes: [UInt8] = [0x05, 0x0d, 0x09, 0x04, 0xa1, 0x01, 0x85, 0x01]
        for _ in 0..<5 {
            bytes += [
                0x05, 0x0d, 0x09, 0x22, 0xa1, 0x02,             // Finger
                0x09, 0x42, 0x15, 0, 0x25, 1, 0x75, 1, 0x95, 1, 0x81, 2,
                0x75, 7, 0x81, 3,                              // padding
                0x09, 0x51, 0x75, 8, 0x25, 0x7f, 0x81, 2,     // contact ID
                0x05, 1, 0x09, 0x30, 0x09, 0x31, 0x26, 0xff, 0x7f,
                0x75, 16, 0x95, 2, 0x81, 2, 0xc0              // X, Y
            ]
        }
        bytes += [5, 13, 9, 0x54, 0x25, 5, 0x75, 8, 0x95, 1, 0x81, 2, // count
                  0x85, 2, 9, 0x55, 0xb1, 2, 0xc0]                     // max contacts
        return Data(bytes)
    }

    func hidVirtualDevice(_ device: HIDVirtualDevice, receivedSetReportRequestOfType type: HIDReportType,
                          id: HIDReportID?, data: Data) async throws {
        throw CocoaError(.featureUnsupported)
    }

    func hidVirtualDevice(_ device: HIDVirtualDevice, receivedGetReportRequestOfType type: HIDReportType,
                          id: HIDReportID?, maxSize: Int) async throws -> Data {
        guard type == .feature, maxSize >= 1 else { throw CocoaError(.featureUnsupported) }
        return Data([5])
    }

    @MainActor static func main() async {
        let before = NSScreen.screens.map { $0.touchCapabilities.rawValue }
        print("До подключения виртуального устройства", before)
        guard let device = HIDVirtualDevice(properties: .init(
            descriptor: descriptor, vendorID: 0xffff, productID: 1, product: "Screener Touch Probe"
        )) else {
            print("Не удалось создать виртуальный сенсорный экран. Проверьте подпись и разрешение HID Virtual Device.")
            return
        }
        await device.activate(delegate: TouchProbe())
        try? await Task.sleep(for: .seconds(2))
        withExtendedLifetime(device) {
            print("После подключения", NSScreen.screens.map { $0.touchCapabilities.rawValue })
        }
    }
}

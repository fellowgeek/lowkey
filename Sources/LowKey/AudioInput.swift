import CoreAudio
import Foundation

struct AudioInput: Identifiable, Equatable {
    // Core Audio can assign a new numeric device ID when the same input reconnects.
    let uid: String
    let name: String
    let deviceID: AudioDeviceID

    var id: String { uid }

    static func available() -> [AudioInput] {
        let devices = (try? AudioHardwareSystem.shared.devices) ?? []
        return devices.compactMap { device in
            guard (try? device.isAlive) == true,
                  let buffers = try? device.inputStreamConfiguration,
                  buffers.contains(where: { $0.mNumberChannels > 0 }),
                  let uid = try? device.uid, !uid.isEmpty,
                  let name = try? device.name else { return nil }
            return AudioInput(uid: uid, name: name, deviceID: device.id)
        }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    @MainActor
    static func observe(_ update: ([AudioInput]) -> Void) async {
        let system = AudioObjectID(kAudioObjectSystemObject)
        var address = PropertyAddress(kAudioHardwarePropertyDevices)
        let (changes, continuation) = AsyncStream<Void>.makeStream(bufferingPolicy: .bufferingNewest(1))
        let listener: AudioObjectPropertyListenerBlock = { _, _ in continuation.yield(()) }
        AudioObjectAddPropertyListenerBlock(system, &address, .main, listener)
        defer { AudioObjectRemovePropertyListenerBlock(system, &address, .main, listener) }

        update(available())
        for await _ in changes { update(available()) }
    }
}

struct AudioInputPreference: Equatable {
    private static let key = "audioInput"
    let uid: String
    let name: String

    init(_ input: AudioInput) {
        uid = input.uid
        name = input.name
    }

    init?(defaults: UserDefaults) {
        guard let saved = defaults.dictionary(forKey: Self.key),
              let uid = saved["uid"] as? String, !uid.isEmpty,
              let name = saved["name"] as? String else { return nil }
        self.uid = uid
        self.name = name
    }

    static func save(_ preference: Self?, to defaults: UserDefaults) {
        defaults.set(preference.map { ["uid": $0.uid, "name": $0.name] }, forKey: key)
    }

    func resolve(in inputs: [AudioInput]) -> AudioInput? {
        inputs.first { $0.uid == uid }
    }
}

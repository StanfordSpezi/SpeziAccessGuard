//
// This source file is part of the Spezi open source project
//
// SPDX-FileCopyrightText: 2026 Stanford University and the project authors (see CONTRIBUTORS.md)
//
// SPDX-License-Identifier: MIT
//

import Foundation
@testable import SpeziAccessGuard
import Testing


@Suite("Access Guard Enforcement")
@MainActor
struct EnforcementTests {
    /// Simulates whether the device is protected by a device passcode.
    @MainActor
    private final class DeviceProtection {
        var isProtected: Bool
        
        init(isProtected: Bool) {
            self.isProtected = isProtected
        }
    }
    
    private struct EmptyPasscodeStore: PasscodeCredentialsStore {
        func retrievePasscodeEntry(for accessGuardId: String) throws -> String? { nil }
        func storePasscodeEntry(_ entry: String, for accessGuardId: String) throws {}
        func deletePasscodeEntry(for accessGuardId: String) throws {}
    }
    
    private static func makeModel(config: CodeAccessGuard, device: DeviceProtection) -> _PasscodeAccessGuardModel {
        _PasscodeAccessGuardModel(
            config: config,
            store: EmptyPasscodeStore(),
            isProtectedDataAvailable: { true },
            isDeviceProtected: { device.isProtected }
        )
    }
    
    private static func fixedCodeGuard(_ enforcement: CodeAccessGuard.Enforcement) -> CodeAccessGuard {
        CodeAccessGuard(.passcode("test.accessguard.enforcement"), fixed: "1234", enforcement: enforcement)
    }
    
    
    @Test("Guards are always enforced by default")
    func defaultEnforcement() {
        let id = AccessGuardIdentifier.passcode("test.accessguard.enforcement")
        let configs = [
            CodeAccessGuard(id, codeFormat: .numeric(4)),
            CodeAccessGuard(id, fixed: "1234"),
            CodeAccessGuard(id, format: .numeric(4)) { _ in .valid }
        ]
        for config in configs {
            #expect(config.enforcement == .always)
            #expect(Self.makeModel(config: config, device: .init(isProtected: true)).isLocked)
        }
    }
    
    @Test("Guard is unlocked if the device is protected, and can't be locked")
    func protectedDevice() {
        let model = Self.makeModel(config: Self.fixedCodeGuard(.ifDeviceUnprotected), device: .init(isProtected: true))
        #expect(!model.isLocked)
        model.lock()
        #expect(!model.isLocked)
        model.willEnterForeground(lastEnteredBackground: .distantPast)
        #expect(!model.isLocked)
    }
    
    @Test("Guard requires the code if the device is unprotected")
    func unprotectedDevice() async {
        let model = Self.makeModel(config: Self.fixedCodeGuard(.ifDeviceUnprotected), device: .init(isProtected: false))
        #expect(model.isLocked)
        #expect(await model.unlock("0000") == .invalid)
        #expect(model.isLocked)
        #expect(await model.unlock("1234") == .valid)
        #expect(!model.isLocked)
        model.lock()
        #expect(model.isLocked)
    }
    
    @Test("Guard without a passcode only offers setup if the device is unprotected", arguments: [true, false])
    func setup(isDeviceProtected: Bool) {
        let config = CodeAccessGuard(
            .passcode("test.accessguard.enforcement"),
            codeFormat: .numeric(4),
            enforcement: .ifDeviceUnprotected
        )
        let model = Self.makeModel(config: config, device: .init(isProtected: isDeviceProtected))
        #expect(model.isLocked == !isDeviceProtected)
        #expect(model.needsSetup)
    }
    
    @Test("Device protection is re-evaluated when the app enters the foreground")
    func deviceProtectionChanges() async {
        let device = DeviceProtection(isProtected: true)
        let model = Self.makeModel(config: Self.fixedCodeGuard(.ifDeviceUnprotected), device: device)
        #expect(!model.isLocked)
        
        // removing the device passcode enforces the guard, even if its timeout hasn't passed
        device.isProtected = false
        model.willEnterForeground(lastEnteredBackground: .now)
        #expect(model.isLocked)
        #expect(await model.unlock("1234") == .valid)
        #expect(!model.isLocked)
        
        // the timeout still applies while the guard is enforced
        model.willEnterForeground(lastEnteredBackground: .distantPast)
        #expect(model.isLocked)
        
        // adding a device passcode lifts the guard
        device.isProtected = true
        model.willEnterForeground(lastEnteredBackground: .now)
        #expect(!model.isLocked)
    }
}

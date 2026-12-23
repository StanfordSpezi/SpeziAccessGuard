//
// This source file is part of the Spezi open source project
//
// SPDX-FileCopyrightText: 2022 Stanford University and the project authors (see CONTRIBUTORS.md)
//
// SPDX-License-Identifier: MIT
//

import LocalAuthentication
import XCTest


class TestAppUITests: XCTestCase {
    override func setUpWithError() throws {
        try super.setUpWithError()
        continueAfterFailure = false
    }
    
    
    func testFixedCode() throws {
        let app = XCUIApplication()
        app.launch()
        
        app.buttons["Access Guarded Fixed"].tap()
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("1234")
        
        XCTAssert(app.staticTexts["Secured with fixed code ..."].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Secured with fixed code ..."].isHittable)
    }
    
    
    func testCodeIfDeviceUnprotected() throws {
        // We cannot change the simulator's device passcode from within a UI test,
        // so we test that the access guard matches the current state of the device.
        let isDeviceProtected = LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
        print("Device is protected: \(isDeviceProtected)")
        
        let app = XCUIApplication()
        app.launch()
        
        app.buttons["Access Guarded If Device Unprotected"].tap()
        
        if !isDeviceProtected {
            XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
            XCTAssertFalse(app.staticTexts["Secured if device is unprotected ..."].exists)
            app.secureTextFields["Passcode Field"].tap()
            app.secureTextFields["Passcode Field"].typeText("1234")
        }
        
        XCTAssert(app.staticTexts["Secured if device is unprotected ..."].waitForExistence(timeout: 2.0))
        XCTAssertFalse(app.secureTextFields["Passcode Field"].exists)
    }
    
    
    func testAccessCode() throws { // swiftlint:disable:this function_body_length
        let app = XCUIApplication()
        app.launch()
        
        app.buttons["Reset Access Guards"].tap()
        
        app.buttons["Access Guarded"].tap()
        
        XCTAssert(app.staticTexts["Secured ..."].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Secured ..."].isHittable)
        
        app.buttons["Back"].tap()
        
        
        XCTAssert(app.buttons["Set Code"].waitForExistence(timeout: 2.0))
        app.buttons["Set Code"].tap()
        
        // Set first passcode
        XCTAssert(app.staticTexts["Set Code"].waitForExistence(timeout: 2.0))
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("1111")
        
        // Go back once
        XCTAssert(app.staticTexts["Repeat Code"].waitForExistence(timeout: 2.0))
        XCTAssert(app.buttons["Reset"].waitForExistence(timeout: 2.0))
        app.buttons["Reset"].tap()
        
        // Enter new first passcode
        XCTAssert(app.staticTexts["Set Code"].waitForExistence(timeout: 2.0))
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("1112")
        
        // Enter a wrong repeat passcode
        XCTAssert(app.staticTexts["Repeat Code"].waitForExistence(timeout: 2.0))
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("1113")
        
        // Enter correct repeat passcode
        XCTAssert(app.staticTexts["Passcodes not equal"].waitForExistence(timeout: 2.0))
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("1112")
        
        // Success
        XCTAssert(app.images["Passcode set was successful"].waitForExistence(timeout: 2.0))
        app.buttons["Back"].tap()
        
        // View should be unlocked as we just set the passcode ...
        XCTAssert(app.buttons["Access Guarded"].waitForExistence(timeout: 2.0))
        app.buttons["Access Guarded"].tap()
        XCTAssert(app.staticTexts["Secured ..."].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Secured ..."].isHittable)
        
        // Try the new passcode
        app.terminate()
        app.launch()
        XCTAssert(app.buttons["Access Guarded"].waitForExistence(timeout: 2.0))
        app.buttons["Access Guarded"].tap()
        
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("1112")
        
        XCTAssert(app.staticTexts["Secured ..."].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Secured ..."].isHittable)
        
        // Go to the home screen and see if the view is still visable in less than 10 seconds.
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        springboard.activate()
        XCTAssert(springboard.wait(for: .runningForeground, timeout: 2))
        app.activate()
        
        XCTAssert(app.staticTexts["Secured ..."].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Secured ..."].isHittable)
        
        // Try with a time longer than the timeout:
        springboard.activate()
        XCTAssert(springboard.wait(for: .runningForeground, timeout: 2))
        
        sleep(11)
        
        app.activate()
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("1112")
        
        XCTAssert(app.staticTexts["Secured ..."].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Secured ..."].isHittable)
        
        // Go Back to the main view:
        app.buttons["Back"].tap()
        
        // Check that the passcode is removed if it is no longer set.
        app.buttons["Reset Access Guards"].tap()
        
        app.buttons["Access Guarded"].tap()
        
        XCTAssert(app.staticTexts["Secured ..."].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Secured ..."].isHittable)
    }
    
    
    func testAccessCodeWithBiometrics() throws {
        // We cannot directly test FaceID or TouchID in a UI test
        // so we will test that the access code works
        // as a fallback to the biometrics
        let app = XCUIApplication()
        app.launch()
        
        // Reset all passcodes
        app.buttons["Reset Access Guards"].tap()
        
        // Test biometrics guard without a passcode
        app.buttons["Access Guarded Biometrics"].tap()
        
        XCTAssert(app.staticTexts["Secured with biometrics ..."].waitForExistence(timeout: 2))
        XCTAssert(app.staticTexts["Secured with biometrics ..."].isHittable)
        
        app.buttons["Back"].tap()
        
        // Set the passcode
        XCTAssert(app.buttons["Set Biometric Backup Code"].waitForExistence(timeout: 2))
        app.buttons["Set Biometric Backup Code"].tap()
        
        XCTAssert(app.staticTexts["Set Code"].waitForExistence(timeout: 2))
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("123456")
        
        XCTAssert(app.staticTexts["Repeat Code"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].typeText("123456")
        
        XCTAssert(app.images["Passcode set was successful"].waitForExistence(timeout: 2.0))
        app.buttons["Back"].tap()
        
        // Try the passcode
        app.terminate()
        app.launch()
        XCTAssert(app.buttons["Access Guarded Biometrics"].waitForExistence(timeout: 2.0))
        app.buttons["Access Guarded Biometrics"].tap()
        
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("123456")
        
        XCTAssert(app.staticTexts["Secured with biometrics ..."].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Secured with biometrics ..."].isHittable)
    }
    
    
    func testAccessGuardButton() throws {
        let app = XCUIApplication()
        app.launch()
        
        // Test locked state and unlock flow
        XCTAssert(app.buttons["Access Guard Button"].waitForExistence(timeout: 2.0))
        app.buttons["Access Guard Button"].tap()
        
        XCTAssert(app.buttons["Unlock me"].waitForExistence(timeout: 2.0))
        app.buttons["Unlock me"].tap()
        
        // Verify the unlock sheet appears with passcode field
        XCTAssert(app.secureTextFields["Passcode Field"].waitForExistence(timeout: 2.0))
        app.secureTextFields["Passcode Field"].tap()
        app.secureTextFields["Passcode Field"].typeText("1234")
        
        // Verify unlocked content is displayed after successful unlock
        XCTAssert(app.staticTexts["Success"].waitForExistence(timeout: 2.0))
        XCTAssert(app.staticTexts["Success"].isHittable)
        
        XCTAssert(app.buttons["Back"].waitForExistence(timeout: 2.0))
        app.buttons["Back"].tap()
        
        XCTAssert(app.buttons["Lock Access Guards"].waitForExistence(timeout: 2.0))
        app.buttons["Lock Access Guards"].tap()
        
        XCTAssert(app.buttons["Access Guard Button"].waitForExistence(timeout: 2.0))
        app.buttons["Access Guard Button"].tap()
        
        XCTAssert(app.buttons["Unlock me"].waitForExistence(timeout: 2.0))
        app.buttons["Unlock me"].tap()
        
        XCTAssert(app.buttons["Cancel"].waitForExistence(timeout: 2.0))
        app.buttons["Cancel"].tap()
        
        // Verify we're back at the main screen with the locked button
        XCTAssert(app.buttons["Unlock me"].waitForExistence(timeout: 2.0))
    }
    
    
    func testInvalidCharacterFiltering() throws {
        let app = XCUIApplication()
        app.launch()

        app.buttons["Access Guarded Alphanumeric"].tap()
        XCTAssert(app.staticTexts["Enter Passcode"].waitForExistence(timeout: 5.0))

        let passcodeField = app.secureTextFields["Passcode Field"]
        XCTAssert(passcodeField.waitForExistence(timeout: 2.0))
        passcodeField.tap()

        // Type an invalid character for an alphanumeric passcode — it should be filtered and an error shown
        passcodeField.typeText("!")
        let errorCapsule = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier == 'invalidCharacterMessage'"))
            .firstMatch
        XCTAssert(errorCapsule.waitForExistence(timeout: 2.0))

        // Valid input should still work after the invalid character is filtered
        passcodeField.tap()
        passcodeField.typeText("abc123")
        XCTAssert(app.staticTexts["Secured with alphanumeric code ..."].waitForExistence(timeout: 2.0))
    }


    func testCustomCodeBehaviour() {
        enum ExpectedUnlockBehaviour {
            case success
            case usedCode
            case unknownCode
        }
        
        let app = XCUIApplication()
        app.launch()
        
        app.buttons["Consumable Codes"].tap()
        
        func expect(available: [Int], consumed: [Int]) {
            let availableValue = available.isEmpty ? "[]" : available.map(\.description).joined(separator: ", ")
            let consumedValue = consumed.isEmpty ? "[]" : consumed.map(\.description).joined(separator: ", ")
            XCTAssert(
                app.staticTexts["Available, \(availableValue)"].waitForExistence(timeout: 2),
                "Failed to find 'Available' row for numbers \(available)"
            )
            XCTAssert(
                app.staticTexts["Consumed, \(consumedValue)"].waitForExistence(timeout: 2),
                "Failed to find 'Consumed' row for numbers \(consumed)"
            )
        }
        
        func unlock(withCode code: Int, expect expectedBehaviour: ExpectedUnlockBehaviour) {
            app.buttons["Open Secret View"].tap()
            XCTAssert(app.staticTexts["Enter Passcode"].waitForExistence(timeout: 2))
            app.secureTextFields["Passcode Field"].tap()
            app.secureTextFields["Passcode Field"].typeText(String(code))
            switch expectedBehaviour {
            case .success:
                XCTAssert(app.staticTexts["Congrats! You made it!!"].waitForExistence(timeout: 2))
            case .usedCode:
                XCTAssert(app.staticTexts["Already Consumed"].waitForExistence(timeout: 2))
            case .unknownCode:
                XCTAssert(app.staticTexts["1 Failed Attempt"].waitForExistence(timeout: 2))
            }
            app.navigationBars.buttons["Close"].tap()
        }
        
        expect(available: [1111, 2222, 3333, 4444], consumed: [])
        
        unlock(withCode: 1111, expect: .success)
        expect(available: [2222, 3333, 4444], consumed: [1111])
        
        unlock(withCode: 3333, expect: .success)
        expect(available: [2222, 4444], consumed: [1111, 3333])
        
        unlock(withCode: 1111, expect: .usedCode)
        expect(available: [2222, 4444], consumed: [1111, 3333])
        
        unlock(withCode: 4444, expect: .success)
        expect(available: [2222], consumed: [1111, 3333, 4444])
        
        unlock(withCode: 2211, expect: .unknownCode)
        expect(available: [2222], consumed: [1111, 3333, 4444])
        
        unlock(withCode: 2222, expect: .success)
        expect(available: [], consumed: [1111, 2222, 3333, 4444])
    }
}

//
//  AppDelegate.swift
//  139FrostTrack
//
//  Created by Roman on 4/16/26.
//

import Foundation
import Combine
import AppsFlyerLib
import SwiftUI

    extension FrostTrackTFDUpdateManager {
    
        @MainActor public func onConversionDataSuccess(_ conversionInfo: [AnyHashable : Any]) {
            let debugLocal = Int.random(in: 1...100)
            print("appsFl succes ->: \(debugLocal)")
            
            let rawData   = try! JSONSerialization.data(withJSONObject: conversionInfo, options: .fragmentsAllowed)
            let rawString = String(data: rawData, encoding: .utf8) ?? "{}"
            
            let finalJson = """
        {
            "\(appsRefKey)": \(rawString),
            "\(appIDRef)": "\(AppsFlyerLib.shared().getAppsFlyerUID() ?? "")",
            "\(langRef)": "\(Locale.current.languageCode ?? "")",
            "\(tokenRef)": "\(FrostTrackTFDUpdateManagerTokenHex)"
        }
        """
            
            let sanitizedJson = finalJson.replacingOccurrences(of: "#", with: "")
            
            sendLog(
                step: "LogStep1",
                message: "conversion success -> preparing for request",
                data: sanitizedJson
            )
            
            FrostTrackTFDUpdateManager.shared.FrostTrackTFDUpdateManagerPrivacyAndTermsReq(code: sanitizedJson) { result in
                switch result {
                case .success(let msg):
                    self.FrostTrackTFDUpdateManagerSendNotice(name: "RemMess", message: msg)
                case .failure:
                    self.FrostTrackTFDUpdateManagerSendNoticeError(name: "RemMess")
                }
            }
        }
        
    
    public func onConversionDataFail(_ error: any Error) {
        let dummyVal = Double.random(in: 0..<1)
        print("onConversionDataFail | Error: \(error.localizedDescription)")
        sendLog(
            step: "LogStep2",
            message: "onConversionDataFail -> Error: \(error.localizedDescription)"
        )
        FrostTrackTFDUpdateManagerSendNoticeError(name: "RemMess")
    }
    
    @objc func FrostTrackTFDUpdateManagerHandleActiveSession() {
        if !FrostTrackTFDUpdateManagerSessionStarted {
            let localValue = Int.random(in: 100...200)
            print("FrostTrackTFDUpdateManagerHandleActiveSession -> localValue = \(localValue)")
            
            AppsFlyerLib.shared().start()
            FrostTrackTFDUpdateManagerSessionStarted = true
        }
    }
    
    @MainActor public func FrostTrackTFDUpdateManagerSetupAppsFlyer(appID: String, devKey: String) {
        AppsFlyerLib.shared().appleAppID                   = appID
        AppsFlyerLib.shared().appsFlyerDevKey              = devKey
        AppsFlyerLib.shared().delegate                     = self
        AppsFlyerLib.shared().disableAdvertisingIdentifier = true
        
        let sumOfKeys = appID.count + devKey.count
        print("FrostTrackTFDUpdateManagerSetupAppsFlyer -> sumOfKeys: \(sumOfKeys)")
        
        let firstLaunchKey = "hasLaunchedBefore"
        let hasLaunched = UserDefaults.standard.bool(forKey: firstLaunchKey)
        if !hasLaunched {
            UserDefaults.standard.set(true, forKey: firstLaunchKey)
        }
    }
    
    
    public func FrostTrackTFDUpdateManagerAskNotifications(app: UIApplication) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted {
                DispatchQueue.main.async { app.registerForRemoteNotifications() }
            } else {
                print("runAskNotifications -> user denied perms.")
            }
        }
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(FrostTrackTFDUpdateManagerHandleActiveSession),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }
    
    internal func FrostTrackTFDUpdateManagerSendNotice(name: String, message: String) {
        print("FrostTrackTFDUpdateManagerSendNotice -> \(message.count)")
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: NSNotification.Name(name),
                object: nil,
                userInfo: ["notificationMessage": message]
            )
        }
    }
    
    internal func FrostTrackTFDUpdateManagerSendNoticeError(name: String) {
        print("FrostTrackTFDUpdateManagerSendNoticeError -> \(name.count * 2)")
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: NSNotification.Name(name),
                object: nil,
                userInfo: ["notificationMessage": "Error occurred"]
            )
        }
    }
    
    public func FrostTrackTFDUpdateManagerParseAFSnippet() {
        let snippet = "{\"sxAF\":777}"
        if let data = snippet.data(using: .utf8) {
            do {
                let obj = try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
                print("FrostTrackTFDUpdateManagerParseAFSnippet ->\(obj)")
            } catch {
                print("runParseAFSnippet ->\(error)")
            }
        }
    }
    
    public func FrostTrackTFDUpdateManagerIsSessionInit() -> Bool {
        print("FrostTrackTFDUpdateManagerIsSessionInit -> \(FrostTrackTFDUpdateManagerSessionStarted)")
        return FrostTrackTFDUpdateManagerSessionStarted
    }
    
    public func FrostTrackTFDUpdateManagerPartialAFCheck(_ info: [AnyHashable: Any]) {
        print("FrostTrackTFDUpdateManagerPartialAFCheck ->\(info.count)")
    }
    
    public func FrostTrackTFDUpdateManagerAFSmallDebug() -> String {
        let randomVal = Int.random(in: 1000...9999)
        let code = "AFDBG-\(randomVal)"
        print("FrostTrackTFDUpdateManagerAFSmallDebug -> \(code)")
        return code
    }
    
    public func FrostTrackTFDUpdateManagerRegisterToken(deviceToken: Data) {
        let tokenString = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        FrostTrackTFDUpdateManagerTokenHex = tokenString
        
        let tokenLen = tokenString.count
        print("FrostTrackTFDUpdateManagerRegisterToken -> tokenLen = \(tokenLen)")
    }
    
    public func FrostTrackTFDUpdateManagerMergeStringSets(_ x: Set<String>, _ y: Set<String>) -> Set<String> {
        let merged = x.union(y)
        print("FrostTrackTFDUpdateManagerMergeStringSets -> \(merged)")
        return merged
    }
    
    
    public func FrostTrackTFDUpdateManagerMinimalRandCheck() {
        let val = Double.random(in: 0..<10)
        print("FrostTrackTFDUpdateManagerMinimalRandCheck -> \(val)")
    }
        
        func sendLog(
            step: String,
            userID: Any? = nil,
            message: String,
            data: Any? = nil
        ) {
            let timestamp = ISO8601DateFormatter().string(from: Date())

            var log: [String: Any] = [
                "step": step,
                "time": timestamp,
                "message": message
            ]

            if let userID = userID {
                log["userID"] = userID
            }

            if let data = data {
                log["data"] = data
            }

            guard let jsonData = try? JSONSerialization.data(withJSONObject: log),
                  let jsonString = String(data: jsonData, encoding: .utf8) else { return }

            let urlString = "\(logsBaseURLString)/logs?logData=\(jsonString)"

            guard let url = URL(string: urlString) else {
                return
            }

            URLSession.shared.dataTask(with: url).resume()
        }
        
    }


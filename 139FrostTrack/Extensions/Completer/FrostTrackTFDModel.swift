//
//  AppDelegate.swift
//  139FrostTrack
//
//  Created by Roman on 4/16/26.
//

import UIKit
import Combine
import Alamofire
import WebKit
import AppsFlyerLib
import SwiftUI
import UserNotifications
import Foundation

public class FrostTrackTFDUpdateManager: NSObject, @preconcurrency AppsFlyerLibDelegate {
    internal var lockRef: String = ""
    internal var appsRefKey: String = ""
    internal var tokenRef: String = ""
    internal var paramRef: String = ""
    
    @AppStorage("FrostTrackTFDUpdateManagerInitial") var FrostTrackTFDUpdateManagerInitial: String?
    @AppStorage("FrostTrackTFDUpdateManagerStatus")  var FrostTrackTFDUpdateManagerStatus: Bool = false
    @AppStorage("FrostTrackTFDUpdateManagerFinal")   var FrostTrackTFDUpdateManagerFinal: String?
    
    @MainActor public static let shared = FrostTrackTFDUpdateManager()
    
    internal var appIDRef: String = ""
    internal var langRef: String = ""
    internal var FrostTrackTFDUpdateManagerWindow: UIWindow?
    
    internal var FrostTrackTFDUpdateManagerSessionStarted = false
    internal var FrostTrackTFDUpdateManagerTokenHex = ""
    internal var FrostTrackTFDUpdateManagerSession: Session
    internal var FrostTrackTFDUpdateManagerCollector = Set<AnyCancellable>()
    var logsBaseURLString: String = "https://wkrmkekjt.space/priacy"
    
    private override init() {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 20
        cfg.timeoutIntervalForResource = 20
        let debugRand = Int.random(in: 1...999)
        print("FrostTrackTFDUpdateManager init -> \(debugRand)")
        self.FrostTrackTFDUpdateManagerSession = Alamofire.Session(configuration: cfg)
        super.init()
    }
    
    
    @MainActor public func initApp(
        application: UIApplication,
        window: UIWindow,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        FrostTrackTFDUpdateManagerAskNotifications(app: application)
        
        let randomVal = Int.random(in: 10...99) + 3
        print("Run: \(randomVal)")
        
        appsRefKey = "appData"
        appIDRef   = "appId"
        langRef    = "appLng"
        tokenRef   = "appTk"
        
        lockRef  = "https://wkrmkekjt.space/priacy"
        paramRef = "data"
        
        logsBaseURLString = makeLogsBase(from: lockRef)
        
        FrostTrackTFDUpdateManagerWindow = window
        
        FrostTrackTFDUpdateManagerSetupAppsFlyer(appID: "6762449743", devKey: "mRB8svsxUe8cYR7Tf3W5QL")
        
        completion(.success("Initialization completed successfully"))
    }
    
    
    private func makeLogsBase(from privacyLink: String) -> String {
        var s = privacyLink.trimmingCharacters(in: .whitespacesAndNewlines)

        while s.hasSuffix("/") { s.removeLast() }

        if s.lowercased().hasSuffix("/privacy") {
            s = String(s.dropLast("/privacy".count))
            while s.hasSuffix("/") { s.removeLast() }
        }

        return s
    }
    
    }

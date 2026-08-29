//
//  Secrets.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation

/// Secure configuration manager for Sahaay API keys and environment secrets.
/// Keys are never hard-coded in source control.
public enum Secrets {
    
    /// Keychain account used for an optional, user-configured API key.
    private static let groqKeyUserDefault = "GROQ_API_KEY"
    
    /// Retrieve the active Groq API Key.
    /// Priority:
    /// 1. ProcessInfo Environment Variable (`GROQ_API_KEY`)
    /// 2. Info.plist / .xcconfig (`GROQ_API_KEY`)
    /// 3. In-App User-Configured Key (stored in the device Keychain)
    /// 4. Empty string (which triggers automatic MockAIService fallback)
    public static var groqAPIKey: String {
        // 1. Check environment variable
        if let envKey = ProcessInfo.processInfo.environment["GROQ_API_KEY"],
           !envKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return envKey.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        // 2. Check Info.plist
        if let plistKey = Bundle.main.object(forInfoDictionaryKey: "GROQ_API_KEY") as? String,
           !plistKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           !plistKey.contains("$(") {
            return plistKey.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        // 3. Check device-local Keychain storage.
        if let savedKey = KeychainStore.string(forKey: groqKeyUserDefault),
           !savedKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return savedKey.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // One-time migration for keys saved by earlier builds. Remove the
        // preference immediately after moving it out of plain app storage.
        if let legacyKey = UserDefaults.standard.string(forKey: groqKeyUserDefault),
           !legacyKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            _ = KeychainStore.set(legacyKey.trimmingCharacters(in: .whitespacesAndNewlines), forKey: groqKeyUserDefault)
            UserDefaults.standard.removeObject(forKey: groqKeyUserDefault)
            return legacyKey.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        return ""
    }
    
    /// Check if a valid Groq API Key is available
    public static var isGroqConfigured: Bool {
        let key = groqAPIKey
        return !key.isEmpty && key.starts(with: "gsk_")
    }
    
    /// Set a custom user Groq API Key at runtime
    public static func setUserGroqKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        _ = KeychainStore.set(trimmed, forKey: groqKeyUserDefault)
        UserDefaults.standard.removeObject(forKey: groqKeyUserDefault)
    }
    
    /// Clear user custom Groq API Key
    public static func clearUserGroqKey() {
        KeychainStore.removeValue(forKey: groqKeyUserDefault)
        UserDefaults.standard.removeObject(forKey: groqKeyUserDefault)
    }
    
    /// Default Groq Model
    public static var groqModel: String {
        UserDefaults.standard.string(forKey: "SAHAAY_GROQ_MODEL") ?? "llama-3.3-70b-versatile"
    }
    
    public static func setGroqModel(_ model: String) {
        UserDefaults.standard.set(model, forKey: "SAHAAY_GROQ_MODEL")
    }
}

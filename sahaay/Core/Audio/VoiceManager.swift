//
//  VoiceManager.swift
//  sahaay
//
//  Created by Sahaay AI Team on 29/08/26.
//

import Foundation
import AVFoundation
import Speech
import Combine

/// Voice assistance manager providing hands-free Text-to-Speech instructions
/// and real-time emergency voice recognition.
@MainActor
public final class VoiceManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    public static let shared = VoiceManager()
    
    @Published public var isSpeaking: Bool = false
    @Published public var isListening: Bool = false
    @Published public var recognizedText: String = ""
    @Published public var speechPermissionGranted: Bool = false
    @Published public var microphonePermissionGranted: Bool = false
    @Published public var isVoiceGuidanceEnabled: Bool = true
    
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    public override init() {
        super.init()
        self.speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: speechLanguageIdentifier))
        self.speechSynthesizer.delegate = self
    }

    private var speechLanguageIdentifier: String {
        switch ProfileStore.shared.profile.preferredLanguage {
        case "Hindi": return "hi-IN"
        case "Tamil": return "ta-IN"
        case "Telugu": return "te-IN"
        case "Bengali": return "bn-IN"
        case "Spanish": return "es-ES"
        case "French": return "fr-FR"
        default: return "en-US"
        }
    }
    
    // MARK: - Permissions
    public func checkPermissions() {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            Task { @MainActor in
                self?.speechPermissionGranted = (authStatus == .authorized)
            }
        }
        
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            Task { @MainActor in
                self?.microphonePermissionGranted = granted
            }
        }
    }
    
    // MARK: - Text to Speech (Instruction Voice)
    public func speak(_ text: String, immediate: Bool = true) {
        guard isVoiceGuidanceEnabled else { return }
        
        if immediate && speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.95 // Slightly slower for clarity during stress
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        // Select enhanced or standard high-quality English voice
        if let voice = AVSpeechSynthesisVoice(language: speechLanguageIdentifier) {
            utterance.voice = voice
        }
        
        // Configure audio session for playback with ducking
        try? AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .spokenAudio, options: [.duckOthers, .defaultToSpeaker])
        try? AVAudioSession.sharedInstance().setActive(true)
        
        isSpeaking = true
        speechSynthesizer.speak(utterance)
    }
    
    public func stopSpeaking() {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }
    
    // MARK: - AVSpeechSynthesizerDelegate
    public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        isSpeaking = false
    }
    
    public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        isSpeaking = false
    }
    
    // MARK: - Speech Recognition (Voice Input)
    public func startListening(onCommand: @escaping (String) -> Void) {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: speechLanguageIdentifier))
        guard !isListening else { return }
        
        // Cancel any active tasks
        recognitionTask?.cancel()
        recognitionTask = nil
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("AudioSession setup error: \(error)")
            return
        }
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else { return }
        recognitionRequest.shouldReportPartialResults = true
        
        let inputNode = audioEngine.inputNode
        
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            if let result = result {
                let transcription = result.bestTranscription.formattedString
                self.recognizedText = transcription
                onCommand(transcription)
            }
            
            if error != nil || (result?.isFinal ?? false) {
                self.stopListening()
            }
        }
        
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        do {
            audioEngine.prepare()
            try audioEngine.start()
            isListening = true
        } catch {
            print("AudioEngine start error: \(error)")
            isListening = false
        }
    }
    
    public func stopListening() {
        guard isListening else { return }
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        isListening = false
    }
}

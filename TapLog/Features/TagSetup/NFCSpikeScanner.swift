//
//  NFCSpikeScanner.swift
//  TapLog
//
//  Created by Sheena Kaw on 12/6/26.
//

import CoreNFC

final class NFCSpikeScanner: NSObject, NFCNDEFReaderSessionDelegate {
    private var session: NFCNDEFReaderSession?

    // Callback: whoever owns the scanner (the view) sets this to receive results.
    // Always called on the main thread, so it's safe to update SwiftUI state.
    var onResult: ((String) -> Void)?

    func begin() {
        guard NFCNDEFReaderSession.readingAvailable else {
            report("❌ NFC not available (simulator or unsupported device)")
            return
        }
        session = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: true)
        session?.alertMessage = "Hold your iPhone near a TapLog sticker."
        session?.begin()
    }

    // OPTIONAL: called once the scan sheet is up and listening
    func readerSessionDidBecomeActive(_ session: NFCNDEFReaderSession) {
        report("✅ Session active, waiting for a tag…")
    }

    // REQUIRED #1: iOS calls this when it reads NDEF data from a tag
    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        guard let record = messages.first?.records.first else {
            report("📭 Tag had no records")
            return
        }

        if let url = record.wellKnownTypeURIPayload() {
            report("🔗 URL record: \(url.absoluteString)")
        } else {
            let (text, _) = record.wellKnownTypeTextPayload()
            report("📝 Text record: \(text ?? "<not text>") | raw bytes: \(record.payload.count)")
        }
    }

    // REQUIRED #2: iOS calls this whenever the session ends, for ANY reason
    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        self.session = nil

        guard let nfcError = error as? NFCReaderError else {
            report("❌ Unknown error: \(error.localizedDescription)")
            return
        }

        switch nfcError.code {
        case .readerSessionInvalidationErrorFirstNDEFTagRead:
            // Success: keep the URL on screen, only log to the console
            print("ℹ️ Session ended normally after a successful read")
        case .readerSessionInvalidationErrorUserCanceled:
            report("👋 Scan cancelled")
        case .readerSessionInvalidationErrorSessionTimeout:
            report("⏰ Timed out: no NDEF data found (blank tag?)")
        default:
            report("❌ Error \(nfcError.code.rawValue): \(nfcError.localizedDescription)")
        }
    }

    // Prints to the Xcode console AND sends the message to the UI.
    // CoreNFC calls delegate methods on a background thread (queue: nil),
    // so we hop to the main thread before touching SwiftUI state.
    private func report(_ message: String) {
        print(message)
        DispatchQueue.main.async {
            self.onResult?(message)
        }
    }
}

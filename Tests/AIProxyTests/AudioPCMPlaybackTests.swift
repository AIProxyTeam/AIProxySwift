//
//  AudioPCMPlaybackTests.swift
//  AIProxyTests
//

#if os(macOS)
import AVFoundation
import Testing
@testable import AIProxy

@AIProxyActor
struct AudioPCMPlaybackTests {
    @Test
    func interruptionDiscardsAnIncompleteSample() async throws {
        let player = try await makeOfflinePlayer()
        defer { player.audioEngine.stop() }

        player.playPCM16Audio(data: Data([0xaa]))
        player.interruptPlayback()
        player.playPCM16Audio(data: Data([0, 0x40, 0, 0xc0]))

        let samples = try render(player.audioEngine)
        #expect(samples == [0.5, -0.5, 0, 0])
    }

    @Test
    func rawAndBase64ChunksSharePartialSamples() async throws {
        let player = try await makeOfflinePlayer()
        defer { player.audioEngine.stop() }

        player.playPCM16Audio(from: Data([0]).base64EncodedString())
        player.playPCM16Audio(from: "invalid!")
        player.playPCM16Audio(data: Data())
        player.playPCM16Audio(data: Data([0x40, 0]))
        player.playPCM16Audio(from: Data([0xc0]).base64EncodedString())

        let samples = try render(player.audioEngine)
        #expect(samples == [0.5, -0.5, 0, 0])
    }

    private func makeOfflinePlayer() async throws -> AudioPCMPlayer {
        let engine = AVAudioEngine()
        let format = try #require(AVAudioFormat(standardFormatWithSampleRate: 24000, channels: 1))
        try engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 4)
        let player = try await AudioPCMPlayer(audioEngine: engine)
        try engine.start()
        return player
    }

    private func render(_ engine: AVAudioEngine) throws -> [Float] {
        let buffer = try #require(AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: 4))
        let status = try engine.renderOffline(4, to: buffer)
        try #require(status == .success)
        let samples = try #require(buffer.floatChannelData?[0])
        return Array(UnsafeBufferPointer(start: samples, count: Int(buffer.frameLength)))
    }
}
#endif

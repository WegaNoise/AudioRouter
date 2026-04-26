//
//  AudioManager.swift
//  AudioRouter
//
//  Created by petar on 26.04.2026.
//

import AVFoundation
import Combine

final class AudioManager: NSObject, ObservableObject {
  private let session = AVAudioSession.sharedInstance()
  private var recorder: AVAudioRecorder?
  private var player: AVAudioPlayer?
  
  @Published var inputs: [AVAudioSessionPortDescription] = []
  @Published var selectedInput: AVAudioSessionPortDescription?
  @Published var isPlaying = false
  
  @Published var outputs: [String] = ["iPhone", "Bluetooth"]
  @Published var selectedOutput: String = "iPhone"
  
  func setup() {
    do {
      try session.setCategory(.playAndRecord, options: [.allowBluetooth, .defaultToSpeaker])
      try session.setActive(true)
      inputs = session.availableInputs ?? []
    } catch {
      print("Session error:", error)
    }
  }
  
  func selectInput(_ input: AVAudioSessionPortDescription) {
    do {
      try session.setPreferredInput(input)
      selectedInput = input
    } catch {
      print("Input error:", error)
    }
  }
  
  func useSpeaker() {
    do {
      try session.overrideOutputAudioPort(.speaker)
    } catch {
      print("Speaker error:", error)
    }
  }
  
  func useDefaultOutput() {
    do {
      try session.overrideOutputAudioPort(.none)
    } catch {
      print("Output error:", error)
    }
  }
  
  func selectOutput(_ output: String) {
    selectedOutput = output
    if output == "iPhone" {
      useSpeaker()
    } else {
      useDefaultOutput()
    }
  }
  
  func startRecording() {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("test.m4a")
    let settings: [String: Any] = [AVFormatIDKey: Int(kAudioFormatMPEG4AAC), AVSampleRateKey: 12000, AVNumberOfChannelsKey: 1]
    do {
      recorder = try AVAudioRecorder(url: url, settings: settings)
      recorder?.record()
    } catch {
      print("Record error:", error)
    }
  }
  
  func stopRecording() {
    recorder?.stop()
  }
  
  func play() {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("test.m4a")
    do {
      player = try AVAudioPlayer(contentsOf: url)
      player?.delegate = self
      player?.play()
      isPlaying = true
    } catch {
      print("Play error:", error)
    }
  }
  
  func stopPlayback() {
    player?.stop()
    isPlaying = false
  }
}

extension AudioManager: AVAudioPlayerDelegate {
  func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    DispatchQueue.main.async {
      self.isPlaying = false
    }
  }
}

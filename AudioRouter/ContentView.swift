//
//  ContentView.swift
//  AudioRouter
//
//  Created by petar on 26.04.2026.
//

import SwiftUI
import AVFoundation

struct ContentView: View {
  @StateObject var audio = AudioManager()
  @State private var isRecording = false
  
  var body: some View {
    ZStack {
      Color.black.ignoresSafeArea()
      VStack(spacing: 24) {
        Text("Audio Router")
          .font(.largeTitle.bold())
          .foregroundColor(.white)
        VStack(alignment: .leading, spacing: 12) {
          Text("Input Device")
            .foregroundColor(.white.opacity(0.7))
            .font(.headline)
          ScrollView(.horizontal, showsIndicators: false) {
            HStack {
              ForEach(audio.inputs, id: \.uid) { input in
                Button {
                  audio.selectInput(input)
                } label: {
                  Text(input.portName)
                    .padding()
                    .background(audio.selectedInput?.uid == input.uid ? Color.blue : Color.white.opacity(0.1))
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
              }
            }
          }
        }
        .padding()
        .background(.white.opacity(0.05))
        .cornerRadius(20)
        
        VStack(alignment: .leading, spacing: 12) {
          Text("Output Device")
            .foregroundColor(.white.opacity(0.7))
            .font(.headline)
          
          ScrollView(.horizontal, showsIndicators: false) {
            HStack {
              ForEach(audio.outputs, id: \.self) { output in
                Button {
                  audio.selectOutput(output)
                } label: {
                  HStack {
                    Image(systemName: output == "iPhone" ? "speaker.wave.2.fill" : "dot.radiowaves.left.and.right")
                    Text(output)
                  }
                  .padding()
                  .background(audio.selectedOutput == output ? Color.purple : Color.white.opacity(0.1))
                  .foregroundColor(.white)
                  .cornerRadius(12)
                }
              }
            }
          }
        }
        .padding()
        .background(.white.opacity(0.05))
        .cornerRadius(20)
        
        Spacer()
        Button {
          if isRecording {
            audio.stopRecording()
          } else {
            audio.startRecording()
          }
          isRecording.toggle()
        } label: {
          ZStack {
            Circle()
              .fill(isRecording ? Color.red : Color.green)
              .frame(width: 90, height: 90)
              .shadow(radius: 10)
            
            Image(systemName: isRecording ? "stop.fill" : "mic.fill")
              .font(.system(size: 32))
              .foregroundColor(.white)
          }
        }
        .padding(.bottom, 20)
        Button {
          if audio.isPlaying {
            audio.stopPlayback()
          } else {
            audio.play()
          }
        } label: {
          Label(
            audio.isPlaying ? "Stop Playback" : "Play Recording",
            systemImage: audio.isPlaying ? "stop.fill" : "play.fill"
          )
          .frame(maxWidth: .infinity)
          .padding()
          .background(audio.isPlaying ? Color.red : Color.blue)
          .cornerRadius(16)
          .foregroundColor(.white)
        }
      }
      .padding()
    }
    .onAppear {
      audio.setup()
      AVAudioSession.sharedInstance().requestRecordPermission { _ in }
    }
  }
}

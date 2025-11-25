//
//  AudioCategoryManager.swift
//  RecorderPlayer
//
//  Created by zw x on 2025/11/25.
//

import Foundation
import AVFoundation
import React

@objcMembers public class AudioCategoryManager: NSObject {
  @objc public static let shared = AudioCategoryManager()
  
  private let session = AVAudioSession.sharedInstance()
  private let enableCategory: [String] = ["ambient", "multiRoute", "playAndRecord", "playback", "record", "soloAmbient"]
  private let enableMode: [String] = ["default", "gameChat", "measurement", "moviePlayback", "spokenAudio", "videoChat", "videoRecording", "voiceChat", "voicePrompt"]
  private let enableOptions: [String] = ["allowAirPlay", "allowBluetooth", "allowBluetoothA2DP", "defaultToSpeaker", "duckOthers","interruptSpokenAudioAndMixWithOthers", "mixWithOthers", "overrideMutedMicrophoneInterruption"]
  
  @objc public func setCategory(
    category: String,
    mode: String,
    options: [String],
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    do {
      try session.setCategory(string2Category(value: category), mode: string2mode(mode: mode), options: optionsHandler(list: options))
      resolve(())
    } catch {
      reject("AUDIO_CATEGORY_SET_ERR", "设置音频会话类型\(mode)失败", error as NSError)
    }
  }
  
  @objc public func setActive(
    active: Bool,
    notifyOthers: Bool = true,
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    do {
      try session.setActive(active, options: notifyOthers ? [.notifyOthersOnDeactivation] : [])
      resolve(())
    } catch {
      reject("AUDIO_CATEGORY_ACTIVE_ERR", "激活 session 失败 - active: \(active) notifiOthers: \(notifyOthers).", error as NSError)
    }
  }
  
  private func string2Category(value: String) -> AVAudioSession.Category {
    if enableCategory.contains(where: { item in
      item == value
    }) {
      switch value {
      case "ambient":
        return .ambient
      case "multiRoute":
        return .multiRoute
      case "playAndRecord":
        return .playAndRecord
      case "playback":
        return .playback
      case "record":
        return .record
      case "soloAmbient":
        return .soloAmbient
      default:
        return .playback
      }
    }
    return .playback
  }
  
  private func string2mode(mode: String) -> AVAudioSession.Mode {
    if enableMode.contains(where: {
      $0 == mode
    }) {
      // 模式合法
      switch mode {
      case "gameChat":
        return .gameChat;
      case "measurement":
        return .measurement
      case "moviePlayback":
        return .moviePlayback
      case "spokenAudio":
        return .spokenAudio
      case "videoChat":
        return .videoChat
      case "videoRecording":
        return .videoRecording
      case "voiceChat":
        return .voiceChat
      case "voicePrompt":
        return .voicePrompt
      default:
        return .default
      }
    }
    return .default
  }
  
  private func optionsHandler(list: [String]) -> AVAudioSession.CategoryOptions {
    var resultList: AVAudioSession.CategoryOptions = []
    for item in list {
      switch item {
      case "allowAirPlay":
        resultList.insert(.allowAirPlay)
      case "allowBluetooth":
        resultList.insert(.allowBluetooth)
      case "allowBluetoothA2DP":
        resultList.insert(.allowBluetoothA2DP)
      case "defaultToSpeaker":
        resultList.insert(.defaultToSpeaker)
      case "duckOthers":
        resultList.insert(.duckOthers)
      case "interruptSpokenAudioAndMixWithOthers":
        resultList.insert(.interruptSpokenAudioAndMixWithOthers)
      case "mixWithOthers":
        resultList.insert(.mixWithOthers)
      case "overrideMutedMicrophoneInterruption":
        resultList.insert(.overrideMutedMicrophoneInterruption)
      default:
        continue
      }
    }
    return resultList
  }
}

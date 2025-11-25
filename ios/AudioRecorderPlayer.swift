//
//  AudioRecorderPlayer.swift
//  RecorderPlayer
//
//  Created by zw x on 2025/11/24.
//

import Foundation
import AVFoundation
import React

@objc(AudioPlayerEmitter)
class AudioPlayerEmitter: RCTEventEmitter {
  private var hasListeners = false
  
  override func supportedEvents() -> [String]! {
    return ["onPlaybackEnded", "onBgmEnded", "onPlaybackStatusChange", "onRecordStatusChange"]
  }
  
  override func startObserving() {
    hasListeners = true
    // 关联 emitter
    AudioRecorderPlayer.shared.emitter = self
    
    // 开始监听
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(playerDidFinish(_:)),
      name: .AVPlayerItemDidPlayToEndTime,
      object: AudioRecorderPlayer.shared.player?.currentItem
    )
    // 监听 bgm
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(bgmDidFinish(_:)),
      name: .AVPlayerItemDidPlayToEndTime,
      object: AudioRecorderPlayer.shared.bgmPlayer?.currentItem
    )
  }
  
  override func stopObserving() {
    hasListeners = false
    AudioRecorderPlayer.shared.emitter = nil
    NotificationCenter.default.removeObserver(self)
  }
  
  func sendStatusEvent(name: String, body: Any?) {
    if hasListeners {
      sendEvent(withName: name, body: body)
    }
  }
  
  @objc private func playerDidFinish(_ notification: Notification) {
    if hasListeners {
      sendEvent(withName: "onPlaybackEnded", body: nil)
    }
  }

  @objc private func bgmDidFinish(_ notification: Notification) {
    if hasListeners {
      sendEvent(withName: "onBgmEnded", body: nil)
    }
  }

  @objc override static func requiresMainQueueSetup() -> Bool {
    // 视情况而定
    return false
  }
}

@objcMembers public class AudioRecorderPlayer: NSObject {
  @objc public static let shared = AudioRecorderPlayer()
  
  // 添加 emitter 引用
   var emitter: AudioPlayerEmitter?
  
  private var bgmUrl: String?
  var bgmPlayer: AVPlayer?
  private var bgmLooper: AVPlayerLooper?
  private var bgmPlayerItem: AVPlayerItem?
  
  var player: AVPlayer?
  private var thePlayerItem: AVPlayerItem?
  private var recordingUrl: URL?
  
  private var recorder: AVAudioRecorder?
  private var recordSettings: [String: Any] = [
    AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
    AVSampleRateKey: 44100,
    AVNumberOfChannelsKey: 1,
    AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
  ]
  
  // MARK: - 播放背景音乐
  @objc
  public func setupBgm(
    file: String,
    loop: Bool = false,
    local: Bool = false,
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    var url: URL? = nil
    if local {
      let components = (file as NSString).deletingPathExtension
      let ext = (file as NSString).pathExtension
      if let resouceUrl = Bundle.main.url(forResource: components, withExtension: ext) {
        url = resouceUrl
        print("加载成功 \(resouceUrl)")
      } else {
        print("没有加载成功 \(file)")
        let error = NSError(
          domain: "AudioRecorderPlayer setupBgm",
          code: -3,
          userInfo: [NSLocalizedDescriptionKey: "Cannot find local resource: \(file)"]
        )
        reject("-3", "Cannot find local resource: \(file)", error)
        return
      }
    } else {
      guard let _url = URL(string: file) else {
        print("URL init failed! \(file)")
        let error = NSError(
          domain: "AudioRecorderPlayer setupBgm",
          code: -1,
          userInfo: [NSLocalizedDescriptionKey: "URL init failed! \(file)"]
        )
        reject("-1", "URL init failed! \(file)", error)
        return
      }
      url = _url
    }
    guard let validUrl = url else {
      let error = NSError(
        domain: "AudioRecorderPlayer setupBgm",
        code: -4,
        userInfo: [NSLocalizedDescriptionKey: "URL is nil for \(file)"]
      )
      reject("-4", "URL is nil for \(file)", error)
      return
    }
    let assest = AVAsset(url: validUrl);
    let playItem = AVPlayerItem(asset: assest)
    bgmPlayerItem = playItem
    
    if loop {
      let queuePlayer = AVQueuePlayer(playerItem: playItem)
      self.bgmPlayer = queuePlayer
      self.bgmLooper = AVPlayerLooper(player: queuePlayer, templateItem: playItem)
    } else {
      self.bgmPlayer = AVPlayer(playerItem: playItem)
    }
    
    NotificationCenter.default.addObserver(self, selector: #selector(bgmPlayerDidReachEnd(_:)), name: .AVPlayerItemDidPlayToEndTime, object: playItem)
    resolve(true)
  }
  
  @objc
  public func playBgm(
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    if bgmPlayer == nil {
      let error = NSError(domain: "AudioRecorderPlayer playBgm", code: -2, userInfo: [NSLocalizedDescriptionKey: "BGM player was not init."])
      reject("-2", "BGM player was not init.", error)
      return
    }
    bgmPlayer?.play()
    resolve(true)
  }
  
  @objc
  public func pauseBgm(
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ){
    if bgmPlayer == nil {
      let error = NSError(domain: "AudioRecorderPlayer playBgm", code: -2, userInfo: [NSLocalizedDescriptionKey: "BGM player was not init."])
      reject("-2", "BGM player was not init.", error)
      return
    }
    bgmPlayer?.pause()
  }
  
  @objc
  public func stopBgm(
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    if bgmPlayer == nil {
      let error = NSError(domain: "AudioRecorderPlayer playBgm", code: -2, userInfo: [NSLocalizedDescriptionKey: "BGM player was not init."])
      reject("-2", "BGM player was not init.", error)
      return
    }
    bgmPlayer?.pause()
    bgmPlayer?.seek(to: .zero)
    bgmPlayer = nil
  }
  
  // MARK: - 播放语音部分
  @objc
  public func setupPlay(
    url: String,
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    guard let url = URL(string: url) else {
      print("URL init failed! \(url)")
      let error = NSError(domain: "AudioRecorderPlayer play", code: -1, userInfo: [NSLocalizedDescriptionKey: "URL init failed! \(url)"])
      reject("-1", "Url init failed! \(url)", error)
      return
    }
    let assest = AVAsset(url: url);
    let playItem = AVPlayerItem(asset: assest)
    player = AVPlayer(playerItem: playItem)
    
    NotificationCenter.default.addObserver(self, selector: #selector(playerDidReachEnd(_:)), name: .AVPlayerItemDidPlayToEndTime, object: playItem)
    resolve(true)
  }
  
  @objc
  public func play(
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    if player == nil {
      let error = NSError(domain: "AudioRecorderPlayer pause", code: -2, userInfo: [NSLocalizedDescriptionKey: "Player was not init."])
      reject("-2", "Payer was not init.", error)
      return
    }
    player?.play()
    emitter?.sendStatusEvent(name: "onPlaybackStatusChange", body: ["status": "playing"])
    resolve(true)
  }
  
  @objc
  public func pause(
    resetCurrentTime: Bool = false,
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    if player == nil {
      let error = NSError(domain: "AudioRecorderPlayer pause", code: -2, userInfo: [NSLocalizedDescriptionKey: "Player was not init."])
      reject("-2", "Payer was not init.", error)
      return
    }
    player?.pause()
    if resetCurrentTime {
      player?.seek(to: .zero)
    }
    emitter?.sendStatusEvent(name: "onPlaybackStatusChange", body: ["status": "paused"])
  }
  
  @objc
  public func stop(
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    if player == nil {
      let error = NSError(domain: "AudioRecorderPlayer stop", code: -2, userInfo: [NSLocalizedDescriptionKey: "Player was not init."])
      reject("-2", "Payer was not init.", error)
      return
    }
    player?.pause()
    player?.seek(to: .zero)
    emitter?.sendStatusEvent(name: "onPlaybackStatusChange", body: ["status": "stopped"])
  }
  
  // MARK: - 录音功能
  
  @objc public func checkRecordPermission(
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    let session = AVAudioSession.sharedInstance()
    let permission = session.recordPermission
    switch permission {
    case .granted:
      // 已授权
      resolve("granted")
    case .denied:
      // 已拒绝
      resolve("denied")
    case .undetermined:
      // 还没决定，需要请求
      resolve("undetermined")
    default:
      reject("CHECK_RECORDING_PERMISSION_ERR", "未知错误", nil)
    }
  }
  
  @objc public func requestRecordPermission(
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    if #available(iOS 17, *) {
      // iOS 17 及以上
      AVAudioApplication.requestRecordPermission(completionHandler: {granted in
        DispatchQueue.main.async {
          resolve(granted)
        }
      })
    } else {
      // ios 16 与之前的版本
      let session = AVAudioSession.sharedInstance()
      session.requestRecordPermission({granted in
        DispatchQueue.main.async {
          resolve(granted)
        }
      })
    }
  }
  
  @objc public func setupRecord(
    type: String,
    rate: NSNumber,
    channels: NSNumber = 1,
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    recordSettings[AVSampleRateKey] = rate.doubleValue
    recordSettings[AVNumberOfChannelsKey] = channels.intValue
    
    switch type {
    case "m4a":
      recordSettings[AVFormatIDKey] = Int(kAudioFormatMPEG4AAC)
      // 对于 AAC，可以选择 quality
      recordSettings[AVEncoderAudioQualityKey] = AVAudioQuality.high.rawValue
    case "pcm":
      recordSettings[AVFormatIDKey] = Int(kAudioFormatLinearPCM)
      // PCM 特有设置
      recordSettings[AVLinearPCMBitDepthKey] = 16  // 比如 16 位
      recordSettings[AVLinearPCMIsBigEndianKey] = false  // 小端
      recordSettings[AVLinearPCMIsFloatKey] = false  // 整数
      // 如果你希望是 .wav，可以指定文件类型
      recordSettings[AVAudioFileTypeKey] = Int(kAudioFileWAVEType)
    default:
      let error = NSError(domain: "AudioRecorderPlayer setupRecord", code: 5, userInfo: [NSLocalizedDescriptionKey: "不支持的类型 \(type)"])
      reject("5", "不支持的类型 \(type)", error)
    }
    resolve(true)
  }
  
  @objc public func startRecording(
    filename: String?,
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    self.emitter?.sendStatusEvent(name: "onRecordStatusChange", body: ["status": "preparing"])

    let tmpDir = FileManager.default.temporaryDirectory
    var persetName = "record.m4a"
    switch (self.recordSettings[AVFormatIDKey] as! Int) {
    case (Int(kAudioFormatLinearPCM)):
      persetName = "record.pcm"
    case (Int(kAudioFormatMPEG4AAC)):
      break
    default: break
    }
    let fileUrl = tmpDir.appendingPathComponent(filename ?? persetName)
    self.recordingUrl = fileUrl
    
    do {
      self.recorder = try AVAudioRecorder(url: fileUrl, settings: self.recordSettings)
      self.recorder?.isMeteringEnabled = true
      self.recorder?.prepareToRecord()
      self.recorder?.record()
      self.emitter?.sendStatusEvent(name: "onRecordStatusChange", body: ["status": "recording"])
      resolve(fileUrl.absoluteString)
    } catch {
      reject("RECORD_INIT_ERROR", "录音初始化失败", error as NSError)
    }
  }
  
  @objc public func stopRecording(
    resolver resolve: @escaping RCTPromiseResolveBlock,
    rejecter reject: @escaping RCTPromiseRejectBlock
  ) {
    guard let recorder = recorder else {
      let err = NSError(domain: "AudioRecorderPlayer", code: -1, userInfo: [NSLocalizedDescriptionKey: "Recorder 未初始化"])
      reject("RECORD_STOP_ERROR", "Recorder 未初始化", err)
      return
    }
    
    let duration = recorder.currentTime
    recorder.stop()
    self.recorder = nil
    
    if duration < 1.0 {
      // 删除文件
      if let url = recordingUrl {
        try? FileManager.default.removeItem(at: url)
      }
      let err = NSError(domain: "AudioRecorderPlayer", code: -5, userInfo: [NSLocalizedDescriptionKey: "录音时间太短"])
      emitter?.sendStatusEvent(name: "onRecordStatusChange", body: ["status": "error", "error": "too_short"])
      reject("RECORD_TOO_SHORT", "录音时间太短", err)
      return
    }

    if let url = recordingUrl {
      emitter?.sendStatusEvent(name: "onRecordStatusChange", body: ["status": "stopped", "url": url.absoluteString])
      resolve(url.absoluteString)
    } else {
      let err = NSError(
        domain: "AudioRecorderPlayer",
        code: 6,
        userInfo: [NSLocalizedDescriptionKey: "录音 URL 为空"]
      )
      reject("NO_RECORDING_URL", "录音 URL 为空", err)
    }
  }
  
  // MARK: - 监听结束
  @objc private func playerDidReachEnd(_ notification: Notification) {
    guard let item = notification.object as? AVPlayerItem else { return }
    print("播放完成 \(item)")
    emitter?.sendStatusEvent(name: "onPlaybackStatusChange", body: ["status": "ended"])
  }
  
  @objc private func bgmPlayerDidReachEnd(_ notification: Notification) {
    guard let item = notification.object as? AVPlayerItem else { return }
    if bgmLooper == nil, item == bgmPlayerItem {
      item.seek(to: .zero, completionHandler: { [weak self] _ in
        self?.bgmPlayer?.play()
      })
    }
  }
  
}

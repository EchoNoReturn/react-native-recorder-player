#import "RecorderPlayer.h"
#import "RecorderPlayerSpec/RecorderPlayerSpec.h"
#import "React/RCTBridgeModule.h"
#import "RecorderPlayer-Swift.h"

@implementation RecorderPlayer

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
    return std::make_shared<facebook::react::NativeRecorderPlayerSpecJSI>(params);
}

+ (NSString *)moduleName
{
  return @"RecorderPlayer";
}

// MARK: - 具体方法实现
// MARK: - BGM 播放
- (void)setupBgm:(nonnull NSString *)file loop:(BOOL)loop local:(BOOL)local resolve:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player setupBgmWithFile:file loop:loop local:local resolver:resolve rejecter:reject];
}

- (void)playBgm:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject { 
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player playBgmWithResolver:resolve rejecter:reject];
}

- (void)pauseBgm:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player pauseBgmWithResolver:resolve rejecter:reject];
}

- (void)stopBgm:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player stopBgmWithResolver:resolve rejecter:reject];
}

// MARK: - 普通播放
- (void)setupPlay:(nonnull NSString *)url resolve:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player setupPlayWithUrl:url resolver:resolve rejecter:reject];
}

- (void)play:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player playWithResolver:resolve rejecter:reject];
}

- (void)pause:(BOOL)resetCurrentTime resolve:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player pauseWithResetCurrentTime:resetCurrentTime resolver:resolve rejecter:reject];
}

- (void)stop:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player stopWithResolver:resolve rejecter:reject];
}

// MARK: - 录音部分
- (void)startRecording:(NSString * _Nullable)filename resolve:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player startRecordingWithFilename:filename resolver:resolve rejecter:reject];
}

- (void)stopRecording:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject {
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player stopRecordingWithResolver:resolve rejecter:reject];
}

- (void)checkRecordPermission:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject { 
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player checkRecordPermissionWithResolver:resolve rejecter:reject];
}


- (void)requestRecordPermission:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject { 
  AudioRecorderPlayer *player = [AudioRecorderPlayer shared];
  [player requestRecordPermissionWithResolver:resolve rejecter:reject];
}

- (void)setActive:(BOOL)active notifyOthers:(BOOL)notifyOthers resolve:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject { 
  AudioCategoryManager *manager = [AudioCategoryManager shared];
  [manager setActiveWithActive:active notifyOthers:notifyOthers resolver:resolve rejecter:reject];
}


- (void)setCategory:(nonnull NSString *)category mode:(nonnull NSString *)mode options:(nonnull NSArray *)options resolve:(nonnull RCTPromiseResolveBlock)resolve reject:(nonnull RCTPromiseRejectBlock)reject { 
  AudioCategoryManager *manager = [AudioCategoryManager shared];
  [manager setCategoryWithCategory:category mode:mode options:options resolver:resolve rejecter:reject];
}

@end

//
//  AliPlayerProxy.h
//  flutter_aliplayer
//
//  Created by aliyun on 2021/5/18.
//

#import <Foundation/Foundation.h>
#import <Flutter/Flutter.h>
#import "FlutterAliPlayerView.h"

#if __has_include(<AliVCSDK_Standard/AliVCSDK_Standard.h>)
#import <AliVCSDK_Standard/AliVCSDK_Standard.h>

#elif __has_include(<AliVCSDK_InteractiveLive/AliVCSDK_InteractiveLive.h>)
#import <AliVCSDK_InteractiveLive/AliVCSDK_InteractiveLive.h>

#elif __has_include(<AliVCSDK_BasicLive/AliVCSDK_BasicLive.h>)
#import <AliVCSDK_BasicLive/AliVCSDK_BasicLive.h>

#elif __has_include(<AliVCSDK_UGC/AliVCSDK_UGC.h>)
#import <AliVCSDK_UGC/AliVCSDK_UGC.h>

#endif

#if __has_include(<RtsSDK/RtsSDK.h>)
#define RTS_SUPPORT
#import <RtsSDK/RtsSDK.h>
#endif

#if __has_include(<AliyunPlayer/AliyunPlayer.h>)
#import <AliyunPlayer/AliyunPlayer.h>
#endif

#define kAliPlayerMethod    @"method"
#define kAliPlayerId        @"playerId"

NS_ASSUME_NONNULL_BEGIN

@interface AliPlayerProxy : NSObject<AVPDelegate, AVPEventReportParamsDelegate, AliPlayerPictureInPictureDelegate,CicadaRenderDelegate>

//@property(nonatomic,strong) FlutterResult result;
@property (nonatomic, copy) FlutterEventSink eventSink;

@property(nonatomic,strong) NSString *snapshotPath;

@property(nonatomic,strong,nullable)AliPlayer *player;

@property(nonatomic,strong) NSString *playerId;

@property(nonatomic,assign) int playerType;

@property(nonatomic,strong) FlutterAliPlayerView *fapv;

// 保存当前 AVKit 控制器。控制器在 didStop 回调完成前不能提前释放，否则 SDK 仍可能回调旧对象。
@property (nonatomic, strong, nullable) AVPictureInPictureController *pipController;

// 串行化 PiP 开关请求，并在停止完成后执行 completion。
- (void)setPictureInPictureEnabled:(BOOL)enabled completion:(dispatch_block_t)completion;

-(void)bindPlayerView:(FlutterAliPlayerView*)fapv;

-(void)enableOnStateChanged:(NSObject<FlutterBinaryMessenger> *)binaryMessenger  enable:(bool)enable;

-(void)enableOnPrepared:(NSObject<FlutterBinaryMessenger> *)binaryMessenger  enable:(bool)enable;

-(void)enableOnRenderingStart:(NSObject<FlutterBinaryMessenger> *)binaryMessenger  enable:(bool)enable;

-(void)enableOnURLExpiredListener:(NSObject<FlutterBinaryMessenger> *)binaryMessenger  enable:(bool)enable;

- (void)enableOnVidAuthExpiredListener:(NSObject<FlutterBinaryMessenger> *)binaryMessenger enable:(bool)enable;

@end

NS_ASSUME_NONNULL_END

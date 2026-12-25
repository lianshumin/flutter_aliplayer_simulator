#import <XCTest/XCTest.h>
#import "AliPlayerProxy.h"

@interface PipTestPlayer : NSObject
@property (nonatomic, strong) NSMutableArray<NSNumber *> *settings;
@end

@implementation PipTestPlayer
- (void)setPictureinPictureDelegate:(id)delegate {}
- (void)setPictureInPictureEnable:(BOOL)enabled {
    [self.settings addObject:@(enabled)];
}
@end

@interface PipTestWindow : NSObject
@property (nonatomic) NSUInteger stops;
@end

@implementation PipTestWindow
- (void)invalidatePlaybackState {}
- (void)stopPictureInPicture { self.stops++; }
@end

@interface AliPlayerPipTests : XCTestCase
@property (nonatomic, strong) AliPlayerProxy *proxy;
@property (nonatomic, strong) PipTestPlayer *player;
@property (nonatomic, strong) PipTestWindow *window;
@end

@implementation AliPlayerPipTests
- (void)setUp {
    [super setUp];
    self.player = [PipTestPlayer new];
    self.player.settings = [NSMutableArray array];
    self.window = [PipTestWindow new];
    self.proxy = [AliPlayerProxy new];
    self.proxy.player = (id)self.player;
    self.proxy.playerId = @"test";
    self.proxy.eventSink = ^(id event) {};
    // 测试从启用 PiP 开始，后续场景只关注关闭和回调时序。
    [self.proxy setPictureInPictureEnabled:YES completion:^{}];
}

- (void)testClosePausedWindowThenResumeAndPauseInline {
    // 用户手动关闭小窗后，停用请求必须等正确的 didStop 回调再执行。
    AVPictureInPictureController *controller = (id)self.window;
    [self.proxy pictureInPictureControllerWillStartPictureInPicture:controller];
    [self.proxy pictureInPictureControllerDidStartPictureInPicture:controller];
    [self.proxy pictureInPictureController:controller setPlaying:NO];
    [self.proxy pictureInPictureControllerWillStopPictureInPicture:controller];

    __block NSUInteger replies = 0;
    [self.proxy setPictureInPictureEnabled:NO completion:^{ replies++; }];
    [self.proxy setPictureInPictureEnabled:NO completion:^{ replies++; }];
    [self.proxy pictureInPictureControllerDidStopPictureInPicture:(id)[PipTestWindow new]];
    [self.proxy pictureInPictureController:controller restoreUserInterfaceForPictureInPictureStopWithCompletionHandler:^(BOOL restored) {
        XCTAssertTrue(restored);
    }];
    XCTAssertEqual(self.proxy.pipController, controller);
    XCTAssertEqual(self.window.stops, 0u);
    XCTAssertEqual(replies, 0u);
    XCTAssertEqualObjects(self.player.settings, (@[@YES]));

    [self.proxy pictureInPictureControllerDidStopPictureInPicture:controller];
    XCTestExpectation *resumed = [self expectationWithDescription:@"resume after didStop returns"];
    [self.proxy setPictureInPictureEnabled:YES completion:^{ [resumed fulfill]; }];
    XCTAssertEqual(replies, 0u);
    [self waitForExpectations:@[resumed] timeout:2];
    XCTAssertEqual(replies, 2u);
    XCTAssertEqualObjects(self.player.settings, (@[@YES, @NO, @YES]));

    [self.proxy setPictureInPictureEnabled:NO completion:^{ replies++; }];
    XCTAssertEqual(replies, 3u);
    XCTAssertEqualObjects(self.player.settings, (@[@YES, @NO, @YES, @NO]));
}

- (void)testDisableDuringStartWaitsForActiveWindowToStop {
    // 停用请求可能早于 AVKit 的 didStart 到达，启动完成后应立即停止窗口。
    AVPictureInPictureController *controller = (id)self.window;
    [self.proxy pictureInPictureControllerWillStartPictureInPicture:controller];
    XCTestExpectation *disabled = [self expectationWithDescription:@"disabled after stop"];
    [self.proxy setPictureInPictureEnabled:NO completion:^{ [disabled fulfill]; }];
    XCTAssertEqual(self.window.stops, 0u);
    [self.proxy pictureInPictureControllerDidStartPictureInPicture:controller];
    XCTAssertEqual(self.window.stops, 1u);
    [self.proxy pictureInPictureControllerWillStopPictureInPicture:controller];
    XCTAssertEqualObjects(self.player.settings, (@[@YES]));
    [self.proxy pictureInPictureControllerDidStopPictureInPicture:controller];
    [self waitForExpectations:@[disabled] timeout:2];
    XCTAssertNil(self.proxy.pipController);
    XCTAssertEqualObjects(self.player.settings, (@[@YES, @NO]));
}

- (void)testFailedStartReleasesPendingDisable {
    // 启动失败同样要释放等待队列，不能让停用请求永久等待。
    AVPictureInPictureController *controller = (id)self.window;
    [self.proxy pictureInPictureControllerWillStartPictureInPicture:controller];
    XCTestExpectation *disabled = [self expectationWithDescription:@"disabled after failed start"];
    [self.proxy setPictureInPictureEnabled:NO completion:^{ [disabled fulfill]; }];
    [self.proxy pictureInPictureController:controller failedToStartPictureInPictureWithError:
        [NSError errorWithDomain:@"test" code:1 userInfo:nil]];
    [self waitForExpectations:@[disabled] timeout:2];
    XCTAssertEqualObjects(self.player.settings, (@[@YES, @NO]));
    XCTAssertEqual(self.window.stops, 0u);
}
@end

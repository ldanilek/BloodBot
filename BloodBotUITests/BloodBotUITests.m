#import <XCTest/XCTest.h>

@interface BloodBotUITests : XCTestCase
@end

@implementation BloodBotUITests

- (XCUIApplication *)launchGame {
    self.continueAfterFailure = NO;
    XCUIDevice.sharedDevice.orientation = UIDeviceOrientationLandscapeLeft;
    XCUIApplication *app = [[XCUIApplication alloc] init];
    [app launch];
    XCTAssertTrue([app.buttons[@"Choose Patient"] waitForExistenceWithTimeout:10]);
    return app;
}

- (void)attachScreen:(NSString *)name {
    XCTAttachment *attachment = [XCTAttachment attachmentWithScreenshot:XCUIScreen.mainScreen.screenshot];
    attachment.name = name;
    attachment.lifetime = XCTAttachmentLifetimeKeepAlways;
    [self addAttachment:attachment];
}

- (XCUICoordinate *)coordinateIn:(XCUIApplication *)app x:(CGFloat)x y:(CGFloat)y {
    return [app coordinateWithNormalizedOffset:CGVectorMake(x / app.frame.size.width, y / app.frame.size.height)];
}

- (void)testLaunchMenuAndStartGame {
    XCUIApplication *app = [self launchGame];
    XCUIElement *patient = app.buttons[@"Choose Patient"];
    XCTAssertTrue(patient.hittable);
    XCTAssertTrue(app.buttons[@"Choose Location"].hittable);
    XCTAssertTrue(app.buttons[@"Choose Disease"].hittable);
    [self attachScreen:@"BloodBot Menu"];

    [patient tap];
    XCUIElement *chooser = app.scrollViews.firstMatch;
    XCTAssertTrue([chooser waitForExistenceWithTimeout:5]);
    [[app coordinateWithNormalizedOffset:CGVectorMake(0.9, 0.5)] tap];
    [[self coordinateIn:app x:app.frame.size.width / 2 y:200] tap];
    XCTAssertFalse(patient.hittable);
    [[app coordinateWithNormalizedOffset:CGVectorMake(0.72, 0.45)] pressForDuration:1.0];
    [self attachScreen:@"BloodBot Gameplay"];
    [app twoFingerTap];
    [self attachScreen:@"BloodBot Pause"];
}

- (void)testStartNavigationTutorial {
    XCUIApplication *app = [self launchGame];
    XCTAssertTrue(app.staticTexts[@"Tutorials"].hittable);
    [[self coordinateIn:app x:app.frame.size.width / 2 - 170 y:634] tap];
    XCTAssertFalse(app.buttons[@"Choose Patient"].hittable);
    [self attachScreen:@"BloodBot Navigation Tutorial"];
}

@end

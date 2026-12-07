#import <XCTest/XCTest.h>

@interface BloodBotUITests : XCTestCase
@end

@implementation BloodBotUITests

- (XCUIApplication *)launchGame {
    self.continueAfterFailure = NO;
    XCUIDevice.sharedDevice.orientation = UIDeviceOrientationLandscapeLeft;
    XCUIApplication *app = [[XCUIApplication alloc] init];
    [app launch];
    XCTAssertTrue([app.buttons[@"Play"] waitForExistenceWithTimeout:10]);
    return app;
}

- (void)attachScreen:(NSString *)name {
    XCTAttachment *attachment = [XCTAttachment attachmentWithScreenshot:XCUIScreen.mainScreen.screenshot];
    attachment.name = name;
    attachment.lifetime = XCTAttachmentLifetimeKeepAlways;
    [self addAttachment:attachment];
}

- (void)testMenuAndPatientSelectionSurvivesRelaunch {
    XCUIApplication *app = [self launchGame];
    XCUIElement *choosePatient = app.buttons[@"Choose Patient"];
    XCTAssertTrue(choosePatient.hittable);
    XCTAssertTrue(app.buttons[@"Choose Location"].hittable);
    XCTAssertTrue(app.buttons[@"Choose Disease"].hittable);
    [self attachScreen:@"BloodBot Menu"];

    BOOL startedAtSue = app.staticTexts[@"Sue"].exists;
    NSString *newPatient = startedAtSue ? @"Larry" : @"Sue";
    [choosePatient tap];
    XCUIElement *chooser = app.scrollViews[@"levelChooser"];
    XCTAssertTrue([chooser waitForExistenceWithTimeout:5]);
    XCUICoordinate *left = [chooser coordinateWithNormalizedOffset:CGVectorMake(0.15, 0.15)];
    XCUICoordinate *right = [chooser coordinateWithNormalizedOffset:CGVectorMake(0.85, 0.15)];
    [(startedAtSue ? right : left) pressForDuration:0.05 thenDragToCoordinate:(startedAtSue ? left : right)];
    XCTAssertTrue([chooser.staticTexts[newPatient] waitForExistenceWithTimeout:5]);
    [[app coordinateWithNormalizedOffset:CGVectorMake(0.9, 0.5)] tap];
    XCTAssertTrue([app.staticTexts[newPatient] waitForExistenceWithTimeout:5]);
    [app terminate];
    [app launch];
    XCTAssertTrue([app.staticTexts[newPatient] waitForExistenceWithTimeout:10]);
}

- (void)testPlayPauseResumeAndQuit {
    XCUIApplication *app = [self launchGame];
    [app.buttons[@"Play"] tap];
    XCUIElement *pause = app.buttons[@"Pause"];
    XCTAssertTrue([pause waitForExistenceWithTimeout:8]);
    [[app coordinateWithNormalizedOffset:CGVectorMake(0.72, 0.45)] pressForDuration:0.5];
    [self attachScreen:@"BloodBot Gameplay"];
    [pause tap];
    XCUIElement *resume = app.buttons[@"Resume"];
    XCTAssertTrue([resume waitForExistenceWithTimeout:8]);
    [resume tap];
    XCTAssertTrue([pause waitForExistenceWithTimeout:8]);
    [pause tap];
    XCTAssertTrue([app.buttons[@"Menu"] waitForExistenceWithTimeout:8]);
    [app.buttons[@"Menu"] tap];
    XCTAssertTrue([app.buttons[@"Play"] waitForExistenceWithTimeout:8]);
}

- (void)testMenuAndPauseRemainUsableInPortrait {
    XCUIApplication *app = [self launchGame];
    XCUIDevice.sharedDevice.orientation = UIDeviceOrientationPortrait;
    XCTAssertTrue(app.frame.size.height > app.frame.size.width);
    NSPredicate *hittable = [NSPredicate predicateWithFormat:@"hittable == YES"];
    XCTNSPredicateExpectation *tutorialReady = [[XCTNSPredicateExpectation alloc] initWithPredicate:hittable object:app.buttons[@"Pathogens"]];
    XCTAssertEqual([XCTWaiter waitForExpectations:@[tutorialReady] timeout:5], XCTWaiterResultCompleted);
    XCTAssertTrue(app.buttons[@"Choose Disease"].hittable);
    [app.buttons[@"Play"] tap];
    XCUIElement *pause = app.buttons[@"Pause"];
    XCTAssertTrue([pause waitForExistenceWithTimeout:8]);
    [pause tap];
    XCTAssertTrue([app.buttons[@"Resume"] waitForExistenceWithTimeout:8]);
    XCTAssertTrue(app.buttons[@"Menu"].hittable);
    [self attachScreen:@"BloodBot Portrait Pause"];
}

- (void)testQuittingFromPausedGameKeepsAHighScoreAfterRotation {
    XCUIApplication *app = [self launchGame];
    NSPredicate *scoreLabel = [NSPredicate predicateWithFormat:@"label BEGINSWITH %@", @"High score for these settings: "];
    XCUIElement *highScore = [[app.staticTexts matchingPredicate:scoreLabel] firstMatch];
    NSInteger previousScore = [[highScore.label componentsSeparatedByString:@": "].lastObject integerValue];
    [app.buttons[@"Play"] tap];
    XCUIElement *pause = app.buttons[@"Pause"];
    XCTAssertTrue([pause waitForExistenceWithTimeout:8]);
    [[app coordinateWithNormalizedOffset:CGVectorMake(0.70, 0.45)] pressForDuration:1.2];
    [pause tap];
    XCUIElement *menu = app.buttons[@"Menu"];
    XCTAssertTrue([menu waitForExistenceWithTimeout:8]);
    [self attachScreen:@"Paused Score"];

    XCUIDevice.sharedDevice.orientation = UIDeviceOrientationPortrait;
    XCUIElement *resume = app.buttons[@"Resume"];
    NSPredicate *hittable = [NSPredicate predicateWithFormat:@"hittable == YES"];
    XCTNSPredicateExpectation *rotation = [[XCTNSPredicateExpectation alloc] initWithPredicate:hittable object:resume];
    XCTAssertEqual([XCTWaiter waitForExpectations:@[rotation] timeout:5], XCTWaiterResultCompleted);
    XCTAssertGreaterThan(app.frame.size.height, app.frame.size.width);
    [self attachScreen:@"Paused Score After Rotation"];
    [menu tap];
    XCTAssertTrue([highScore waitForExistenceWithTimeout:8]);
    NSInteger savedScore = [[highScore.label componentsSeparatedByString:@": "].lastObject integerValue];
    XCTAssertGreaterThanOrEqual(savedScore, MAX(1, previousScore));
    [self attachScreen:@"High Score After Quitting"];
    [app terminate];
    [app launch];
    NSString *savedScoreLabel = [NSString stringWithFormat:@"High score for these settings: %ld", (long)savedScore];
    XCTAssertTrue([app.staticTexts[savedScoreLabel] waitForExistenceWithTimeout:10]);
}

- (void)testEachTutorialOpensAndCanReturnToMenu {
    XCUIApplication *app = [self launchGame];
    for (NSString *title in @[@"Navigation", @"Obstacles", @"Pathogens"]) {
        XCTAssertTrue([app.buttons[title] waitForExistenceWithTimeout:8]);
        [app.buttons[title] tap];
        XCUIElement *pause = app.buttons[@"Pause"];
        XCTAssertTrue([pause waitForExistenceWithTimeout:8]);
        if ([title isEqualToString:@"Navigation"]) [self attachScreen:@"BloodBot Navigation Tutorial"];
        [pause tap];
        XCTAssertTrue([app.buttons[@"Menu"] waitForExistenceWithTimeout:8]);
        [app.buttons[@"Menu"] tap];
        XCTAssertTrue([app.buttons[@"Play"] waitForExistenceWithTimeout:8]);
    }
}

@end

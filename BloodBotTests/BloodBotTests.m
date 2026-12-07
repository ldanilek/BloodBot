//
//  BloodBotTests.m
//  BloodBotTests
//
//  Created by Lee Danilek on 3/5/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import <XCTest/XCTest.h>
#import "../BloodBot/BBChooserViewController.h"
#import "../BloodBot/BBMenuViewController.h"
#import "../BloodBot/BBMyScene.h"

@interface BBMyScene (Testing)
- (void)createObjects;
- (void)addPathogen;
- (NSSet<BBPathogen *> *)pathogens;
- (SKLabelNode *)powerLabel;
- (SKLabelNode *)tutorialLabel;
- (int)pathogensMissed;
@end

@interface BBSpawnCountingScene : BBMyScene
@property NSUInteger spawnTicks;
@end

@implementation BBSpawnCountingScene
- (void)createObjects {
    self.spawnTicks++;
}
@end

@interface BloodBotTests : XCTestCase

@end

@implementation BloodBotTests

- (void)setUp
{
    [super setUp];
    // Put setup code here. This method is called before the invocation of each test method in the class.
}

- (void)tearDown
{
    // Put teardown code here. This method is called after the invocation of each test method in the class.
    [super tearDown];
}

- (void)testExample
{
    //XCTFail(@"No implementation for \"%s\"", __PRETTY_FUNCTION__);
}

- (void)testChooserRemainsAPopoverInCompactWidth {
    UIWindowScene *scene = (UIWindowScene *)UIApplication.sharedApplication.connectedScenes.anyObject;
    UIWindow *window = [[UIWindow alloc] initWithWindowScene:scene];
    window.traitOverrides.horizontalSizeClass = UIUserInterfaceSizeClassCompact;
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:@"Main_iPad" bundle:nil];
    BBMenuViewController *menu = [storyboard instantiateInitialViewController];
    window.rootViewController = menu;
    window.hidden = NO;
    [menu.view layoutIfNeeded];
    XCTAssertEqual(menu.traitCollection.horizontalSizeClass, UIUserInterfaceSizeClassCompact);

    UIButton *patient = (UIButton *)[menu.view viewWithTag:BBPersonChooser];
    [patient sendActionsForControlEvents:UIControlEventTouchUpInside];
    BBChooserViewController *chooser = (BBChooserViewController *)menu.presentedViewController;
    XCTAssertTrue([chooser isKindOfClass:BBChooserViewController.class]);
    NSPredicate *presented = [NSPredicate predicateWithFormat:@"beingPresented == NO"];
    XCTNSPredicateExpectation *presentation = [[XCTNSPredicateExpectation alloc] initWithPredicate:presented object:chooser];
    XCTAssertEqual([XCTWaiter waitForExpectations:@[presentation] timeout:5], XCTWaiterResultCompleted);
    [chooser.view layoutIfNeeded];
    XCTAssertTrue([chooser.presentationController isKindOfClass:UIPopoverPresentationController.class]);
    XCTAssertLessThan(chooser.view.bounds.size.width, menu.view.bounds.size.width);
    [menu dismissViewControllerAnimated:NO completion:nil];
    window.hidden = YES;
}

- (BBMyScene *)makeScene {
    BBMyScene *scene = [[BBMyScene alloc] initWithSize:CGSizeMake(1024, 768)];
    scene.levelType = (BBLevelType){BBPersonAverage, BBLocationVenaCava, BBPathogenTB};
    return scene;
}

- (void)testEveryNewGameDisplaysStartingFuel {
    BBMyScene *first = [self makeScene];
    [first update:1];
    XCTAssertEqualObjects(first.powerLabel.text, @"Fuel: 15");
    BBMyScene *second = [self makeScene];
    [second update:1];
    XCTAssertEqualObjects(second.powerLabel.text, @"Fuel: 15");
}

- (void)testPauseFreezesScoreAndTutorialClock {
    BBMyScene *scene = [self makeScene];
    scene.tutorialName = @"Navigation";
    for (int i = 0; i <= 5; i++) [scene update:100 + i * 0.25];
    XCTAssertEqual(scene.score, 6);
    XCTAssertEqualObjects(scene.tutorialLabel.text, @"Navigation");
    scene.stopped = YES;
    [scene update:200];
    XCTAssertEqual(scene.score, 6);
    XCTAssertEqualObjects(scene.tutorialLabel.text, @"Navigation");

    scene.stopped = NO;
    for (int i = 0; i <= 3; i++) [scene update:200 + i * 0.25];
    XCTAssertEqual(scene.score, 10);
    XCTAssertEqualObjects(scene.tutorialLabel.text, @"You are controlling a blue robot in someone's bloodstream");
}

- (void)testSpawnClockCatchesUpWithoutDroppingFrameOvershoot {
    BBSpawnCountingScene *scene = [[BBSpawnCountingScene alloc] initWithSize:CGSizeMake(1024, 768)];
    scene.levelType = (BBLevelType){BBPersonAverage, BBLocationVenaCava, BBPathogenTB};
    [scene update:1];
    [scene update:1.45];
    XCTAssertEqual(scene.spawnTicks, 2);
    [scene update:1.65];
    XCTAssertEqual(scene.spawnTicks, 3);
}

- (void)testTutorialClockPreservesTheOriginalMessageDeadlines {
    BBMyScene *scene = [self makeScene];
    scene.tutorialName = @"Navigation";
    for (int i = 0; i <= 7; i++) [scene update:100 + i * 0.3125];
    XCTAssertEqualObjects(scene.tutorialLabel.text, @"You are controlling a blue robot in someone's bloodstream");
    for (int i = 8; i <= 32; i++) [scene update:100 + i * 0.3125];
    XCTAssertEqualObjects(scene.tutorialLabel.text, @"Hold down your finger to attract the robot");
}

- (void)testEscapedPathogenStopsBeingTracked {
    BBMyScene *scene = [self makeScene];
    [scene addPathogen];
    BBPathogen *pathogen = scene.pathogens.anyObject;
    pathogen.position = [scene convertPoint:CGPointMake(-80, 200) toNode:scene.plasma];
    [scene update:1];
    XCTAssertFalse(pathogen.attached);
    XCTAssertEqual(scene.pathogens.count, 0);
    XCTAssertEqual(scene.pathogensMissed, 1);
    [scene update:1.1];
    XCTAssertEqual(scene.pathogensMissed, 1);
}

- (void)testSceneDoesNotOwnItsObjectsThroughARetainCycle {
    __weak BBMyScene *releasedScene;
    __strong BBObject *player;
    @autoreleasepool {
        BBMyScene *scene = [self makeScene];
        releasedScene = scene;
        player = scene.player;
        XCTAssertEqual(player.delegate, scene);
    }
    XCTAssertNil(releasedScene);
    XCTAssertNil(player.delegate);
}

@end

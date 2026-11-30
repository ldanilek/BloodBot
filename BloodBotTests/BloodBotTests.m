//
//  BloodBotTests.m
//  BloodBotTests
//
//  Created by Lee Danilek on 3/5/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import <XCTest/XCTest.h>
#import "../BloodBot/BBMyScene.h"

@interface BBMyScene (Testing)
- (void)addPathogen;
- (NSSet<BBPathogen *> *)pathogens;
- (SKLabelNode *)powerLabel;
- (SKLabelNode *)tutorialLabel;
- (int)pathogensMissed;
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

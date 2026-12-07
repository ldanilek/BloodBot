//
//  BBViewController.m
//  BloodBot
//
//  Created by Lee Danilek on 3/5/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "BBViewController.h"
#import "BBMyScene.h"
#import "BBGameOverViewController.h"

@interface BBViewController () <BBGameOverProtocol>

@property BOOL opened;
@property BBMyScene *scene;
@property BBLevelType levelType;

@property BOOL leaving;
@property UIImage *storedScreenshot;
@property NSString *storedMessage;

@end

@implementation BBViewController

- (UIImage *)screenShot {
    CGRect bounds = self.view.bounds;
    if (CGRectIsEmpty(bounds)) return nil;
    UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithBounds:bounds];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *context) {
        [self.view drawViewHierarchyInRect:bounds afterScreenUpdates:YES];
    }];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"GameOver"] || [segue.identifier isEqualToString:@"Pause"]) {
        BBGameOverViewController *gameOver = segue.destinationViewController;
        if (!self.tutorialName) {
            gameOver.highScore=[self.delegate scoreIsHighscore:self.scene.score];
            [self.delegate gameHasScore:self.scene.score];
        }
        gameOver.initialImage = self.storedScreenshot;
        gameOver.delegate=self;
        gameOver.justPaused = [segue.identifier isEqualToString:@"Pause"];
        gameOver.message = self.storedMessage;
    }
}

- (void)toMenu:(BBGameOverViewController *)vc {
    [self dismissViewControllerAnimated:NO completion:^{
        [self.delegate gameOver:self];
    }];
}

- (void)playerGone:(NSNotification *)gameOverNotification  {
    if (!self.leaving) {
        //if (!self.tutorialName) [self.delegate gameHasScore:self.scene.score];
        self.leaving=YES;
        self.scene.physicsWorld.speed=0;
        self.scene.speed=0;
        //present game over interface
        self.storedScreenshot=[self screenShot];
        self.storedMessage=gameOverNotification.object;
        [self performSegueWithIdentifier:@"GameOver" sender:self];
    }
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playerGone:) name:PLAYER_DESTROYED object:nil];
    
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.scene viewDidAppear];
}

- (void)viewDidLayoutSubviews {
    if (!self.opened) {
        // Configure the view.
        SKView * skView = (SKView *)self.view;
        
        //I think these are for debugging
        skView.showsFPS = YES;
        skView.showsNodeCount = YES;
        
        // Create and configure the scene.
        self.scene = [BBMyScene sceneWithSize:skView.bounds.size];
        self.scene.scaleMode = SKSceneScaleModeAspectFill;
        self.scene.levelType=self.levelType;
        self.scene.tutorialName=self.tutorialName;
        
        // Present the scene.
        [skView presentScene:self.scene];
        
        UITapGestureRecognizer *tapper = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showMenu:)];
        tapper.numberOfTouchesRequired=2;
        [self.view addGestureRecognizer:tapper];
    }
    self.opened=YES;
}

- (void)showMenu:(UITapGestureRecognizer *)tapper {
    self.scene.stopped=!self.scene.stopped;
    //if (!self.tutorialName) [self.delegate gameHasScore:self.scene.score];
    self.scene.touches = 0;
    self.storedScreenshot=[self screenShot];
    [self performSegueWithIdentifier:@"Pause" sender:tapper];
}

- (void)resume:(BBGameOverViewController *)vc {
    [self dismissViewControllerAnimated:NO completion:^{
        self.scene.touches=0;
        self.scene.stopped=NO;
    }];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Release any cached data, images, etc that aren't in use.
}

@end

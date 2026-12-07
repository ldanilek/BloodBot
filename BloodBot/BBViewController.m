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
        gameOver.justPaused = [segue.identifier isEqualToString:@"Pause"];
        if (!self.tutorialName && !gameOver.justPaused) {
            gameOver.highScore=[self.delegate scoreIsHighscore:self.scene.score];
            [self.delegate gameHasScore:self.scene.score];
        }
        gameOver.initialImage = self.storedScreenshot;
        gameOver.delegate=self;
        gameOver.message = self.storedMessage;
    }
}

- (void)toMenu:(BBGameOverViewController *)vc {
    if (vc.justPaused && !self.tutorialName) [self.delegate gameHasScore:self.scene.score];
    [self dismissViewControllerAnimated:NO completion:^{
        [self.delegate gameOver:self];
    }];
}

- (void)playerGone:(NSNotification *)gameOverNotification  {
    if (!self.leaving) {
        self.leaving=YES;
        //present game over interface
        self.storedScreenshot=[self screenShot];
        self.storedMessage=gameOverNotification.userInfo[@"message"];
        [self performSegueWithIdentifier:@"GameOver" sender:self];
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.scene viewDidAppear];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (!self.opened && !CGRectIsEmpty(self.view.bounds)) {
        // Configure the view.
        SKView * skView = (SKView *)self.view;
        
        // Create and configure the scene.
        self.scene = [BBMyScene sceneWithSize:skView.bounds.size];
        self.scene.scaleMode = SKSceneScaleModeAspectFit;
        self.scene.levelType=self.levelType;
        self.scene.tutorialName=self.tutorialName;
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(playerGone:) name:PLAYER_DESTROYED object:self.scene];
        skView.backgroundColor = UIColor.blackColor;
        [skView presentScene:self.scene];
        
        UITapGestureRecognizer *tapper = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showMenu:)];
        tapper.numberOfTouchesRequired=2;
        [self.view addGestureRecognizer:tapper];

        UIButton *pause = [UIButton buttonWithType:UIButtonTypeSystem];
        [pause setTitle:@"Pause" forState:UIControlStateNormal];
        [pause setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        pause.backgroundColor = [UIColor colorWithWhite:0 alpha:0.6];
        pause.layer.cornerRadius = 10;
        pause.translatesAutoresizingMaskIntoConstraints = NO;
        [pause addTarget:self action:@selector(showMenu:) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:pause];
        [NSLayoutConstraint activateConstraints:@[
            [pause.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
            [pause.trailingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.trailingAnchor constant:-12],
            [pause.widthAnchor constraintEqualToConstant:72],
            [pause.heightAnchor constraintEqualToConstant:44]
        ]];
        self.opened=YES;
    }
}

- (void)showMenu:(id)sender {
    if (self.scene.stopped || self.presentedViewController) return;
    self.scene.stopped=YES;
    [self.scene resetTouchInput];
    self.storedScreenshot=[self screenShot];
    [self performSegueWithIdentifier:@"Pause" sender:sender];
}

- (void)resume:(BBGameOverViewController *)vc {
    [self dismissViewControllerAnimated:NO completion:^{
        [self.scene resetTouchInput];
        self.scene.stopped=NO;
    }];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Release any cached data, images, etc that aren't in use.
}

@end

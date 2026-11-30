//
//  BBGameOverViewController.m
//  BloodBot
//
//  Created by Lee Danilek on 3/14/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "BBGameOverViewController.h"
#import "BBButtonView.h"

@interface BBGameOverViewController () <BBButtonDelegate>

@property (nonatomic, weak) UIImageView *screenshot;
@property (nonatomic) BBButtonView *menuButton;
@property (nonatomic) UIView *detailView;

@end

@implementation BBGameOverViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor=[UIColor blackColor];

    UIImageView *imageView = [[UIImageView alloc] initWithImage:self.initialImage];
    imageView.contentMode=UIViewContentModeScaleAspectFit;
    imageView.alpha=.5;
    [self.view addSubview:imageView];
    self.screenshot=imageView;

    BBButtonView *menu = [[BBButtonView alloc] initWithFrame:CGRectZero];
    menu.text=@"Menu";
    menu.delegate=self;
    [self.view addSubview:menu];
    self.menuButton=menu;

    if (self.justPaused) {
        BBButtonView *resume = [[BBButtonView alloc] initWithFrame:CGRectZero];
        resume.text=@"Resume";
        resume.delegate=self;
        self.detailView=resume;
    } else {
        UILabel *message = [[UILabel alloc] initWithFrame:CGRectZero];
        message.textAlignment=NSTextAlignmentCenter;
        message.textColor=UIColor.whiteColor;
        message.numberOfLines=0;
        message.font=[UIFont fontWithName:BBFONT size:self.highScore ? 60 : 20];
        message.text=self.highScore ? @"High Score!" : self.message;
        self.detailView=message;
    }
    [self.view addSubview:self.detailView];
}

- (void)buttonPressed:(BBButtonView *)button {
    if ([button.text isEqualToString:@"Menu"]) {
        [self.delegate toMenu:self];
    } else if ([button.text isEqualToString:@"Resume"]) {
        [self.delegate resume:self];
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.screenshot.frame=self.view.bounds;
    CGRect safe=self.view.safeAreaLayoutGuide.layoutFrame;
    CGFloat centerX=CGRectGetMidX(safe);
    CGFloat centerY=CGRectGetMidY(safe);
    self.menuButton.frame=CGRectMake(centerX-50, centerY-25, 100, 50);
    CGFloat detailWidth=self.justPaused ? 100 : MIN(560, MAX(0, CGRectGetWidth(safe)-32));
    CGFloat detailHeight=self.justPaused ? 50 : MIN(180, MAX(0, CGRectGetHeight(safe)/2-40));
    CGFloat detailCenterY=centerY-MIN(150, 0.26*CGRectGetHeight(safe));
    self.detailView.frame=CGRectMake(centerX-detailWidth/2, detailCenterY-detailHeight/2, detailWidth, detailHeight);
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end

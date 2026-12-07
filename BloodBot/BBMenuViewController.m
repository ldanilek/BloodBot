//
//  BBMenuViewController.m
//  BloodBot
//
//  Created by Lee Danilek on 3/7/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "BBMenuViewController.h"
#import "BBMyScene.h"
#import "BBButtonView.h"
#import "BBChooserViewController.h"
#import "BBViewController.h"

#define HIGH_SCORE_KEY @"High scores for each level"

@interface BBMenuViewController () <BBButtonDelegate, BBChooserDelegate, BBGameDelegate, UIPopoverPresentationControllerDelegate>

@property (nonatomic) IBOutletCollection(UIButton) NSArray<UIButton *> *choiceButtons;
@property (nonatomic, weak) IBOutlet UILabel *tutorialsLabel;
@property (nonatomic) BBButtonView *playButton;
@property (nonatomic) NSArray<BBButtonView *> *tutorialButtons;

@property BBPerson personSelected;
@property BBPathogenType pathogenSelected;
@property BBLocation locationSelected;

@end

@implementation BBMenuViewController

- (void)gameOver:(BBViewController *)vc {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)gameHasScore:(int)score {
    [self scoreAchieved:score];
}

- (BOOL)scoreIsHighscore:(int)score {
    return [self highScore]<score;
}

- (BBLevelType)currentLevel {
    BBLevelType levelType;
    levelType.person=self.personSelected;
    levelType.pathogenType=self.pathogenSelected;
    levelType.location=self.locationSelected;
    return levelType;
}

- (NSString *)levelHash {
    return [[NSNumber numberWithInteger:levelHash(self.currentLevel)] description];
}

//for current level
- (void)scoreAchieved:(int)score {
    if (score>[self highScore]) {
        NSMutableDictionary *dict = [[[NSUserDefaults standardUserDefaults] dictionaryForKey:HIGH_SCORE_KEY] mutableCopy];
        if (!dict) dict = [NSMutableDictionary dictionary];
        [dict setObject:[NSNumber numberWithInt:score] forKey:self.levelHash];
        [[NSUserDefaults standardUserDefaults] setObject:dict forKey:HIGH_SCORE_KEY];
        self.highScoreLabel.text=[NSString stringWithFormat:@"High score for these settings: %d", [self highScore]];
    }
}

//for current level
- (int)highScore {
    NSDictionary *dict = [[NSUserDefaults standardUserDefaults] dictionaryForKey:HIGH_SCORE_KEY];
    return [[dict objectForKey:self.levelHash] intValue];
}

- (void)choose:(int)choice forType:(BBChooserType)type named:(NSString *)choiceName {
    if (type==BBPersonChooser) {
        self.personSelected=choice;
        self.personLabel.text=choiceName;
    } else if (type==BBLocationChooser) {
        self.locationSelected=choice;
        self.locationLabel.text=choiceName;
    } else if (type==BBPathogenChooser) {
        self.pathogenSelected=choice;
        self.pathogenLabel.text=choiceName;
    }
    self.highScoreLabel.text=[NSString stringWithFormat:@"High score for these settings: %d", [self highScore]];
}

- (void)chooser:(BBChooserViewController *)chooser chose:(int)chosen named:(NSString *)choiceName {
    [self choose:chosen forType:chooser.chooserType named:choiceName];
    [self saveLevel];
}

- (void)buttonPressed:(BBButtonView *)button {
    [self performSegueWithIdentifier:@"Play" sender:button];
}

#define TUTORIALS @[@"Navigation", @"Obstacles", @"Pathogens"]

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(UIView *)sender {
    if ([segue.identifier isEqualToString:@"Play"]) {
        BBViewController *game = segue.destinationViewController;
        game.levelType = self.currentLevel;
        game.delegate = self;
        NSString *title = [(BBButtonView *)sender currentTitle];
        if ([TUTORIALS containsObject:title]) {
            game.tutorialName = title;
        }
    } else {
        BBChooserViewController *chooser = segue.destinationViewController;
        chooser.preferredContentSize = CGSizeMake(300, 400);
        chooser.popoverPresentationController.delegate = self;
        chooser.chooserType=(BBChooserType)sender.tag;
        chooser.delegate=self;
        switch ((BBChooserType)sender.tag) {
            case BBPathogenChooser:
            chooser.currentChoice=self.pathogenSelected;
            break;
            
            case BBLocationChooser:
            chooser.currentChoice=self.locationSelected;
            break;
            
            case BBPersonChooser:
            chooser.currentChoice=self.personSelected;
            break;
            
            default:
            break;
        }
    }
}

- (UIModalPresentationStyle)adaptivePresentationStyleForPresentationController:(UIPresentationController *)controller traitCollection:(UITraitCollection *)traitCollection {
    return UIModalPresentationNone;
}

- (BBButtonView *)makeButton:(NSString *)buttonText {
    BBButtonView *button = [[BBButtonView alloc] initWithFrame:CGRectZero];
    button.delegate=self;
    button.text=buttonText;
    button.buttonColor=[UIColor redColor];
    button.textColor=[UIColor whiteColor];
    return button;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.playButton = [self makeButton:@"Play"];
    [self.view addSubview:self.playButton];
    NSMutableArray<BBButtonView *> *buttons = [NSMutableArray array];
    for (NSString *name in TUTORIALS) {
        BBButtonView *button = [self makeButton:name];
        [self.tutorialsView addSubview:button];
        [buttons addObject:button];
    }
    self.tutorialButtons = buttons;

    BBLevelType savedLevel = [self.class savedLevel];
    [self choose:savedLevel.location forType:BBLocationChooser named:LOCATION_NAMES[savedLevel.location]];
    [self choose:savedLevel.pathogenType forType:BBPathogenChooser named:PATHOGEN_NAMES[savedLevel.pathogenType]];
    [self choose:savedLevel.person forType:BBPersonChooser named:PEOPLE_NAMES[savedLevel.person]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect safe = self.view.safeAreaLayoutGuide.layoutFrame;
    CGFloat centerX = CGRectGetMidX(safe);
    CGFloat top = CGRectGetMinY(safe);
    CGFloat columnsWidth = MIN(582, CGRectGetWidth(safe));
    CGFloat columnWidth = columnsWidth / 3;
    NSArray<UILabel *> *labels = @[self.pathogenLabel, self.locationLabel, self.personLabel];
    for (UIButton *button in self.choiceButtons) {
        CGFloat x = centerX + (1 - button.tag) * columnWidth - columnWidth / 2;
        UILabel *label = labels[button.tag];
        label.adjustsFontSizeToFitWidth = YES;
        label.frame = CGRectMake(x, top + 11, columnWidth, 42);
        button.titleLabel.adjustsFontSizeToFitWidth = YES;
        button.frame = CGRectMake(x, top + 53, columnWidth, 44);
    }
    self.highScoreLabel.frame = CGRectMake(centerX - columnsWidth / 2, top + 99, columnsWidth, 21);
    self.playButton.frame = CGRectMake(centerX - 75, top + 180, 150, 44);

    CGFloat tutorialTop = top + MAX(238, CGRectGetHeight(safe) * 0.75);
    self.tutorialsLabel.frame = CGRectMake(CGRectGetMinX(safe), tutorialTop, CGRectGetWidth(safe), 21);
    self.tutorialsView.frame = CGRectMake(CGRectGetMinX(safe), tutorialTop + 24, CGRectGetWidth(safe), 60);
    CGFloat gap = 12;
    CGFloat tutorialWidth = MIN(150, MAX(100, (CGRectGetWidth(safe) - gap * 2) / 3));
    CGFloat rowWidth = tutorialWidth * 3 + gap * 2;
    CGFloat x = MAX(0, (CGRectGetWidth(safe) - rowWidth) / 2);
    for (BBButtonView *button in self.tutorialButtons) {
        button.frame = CGRectMake(x, 0, tutorialWidth, 50);
        x += tutorialWidth + gap;
    }
    self.tutorialsView.contentSize = CGSizeMake(MAX(rowWidth, CGRectGetWidth(safe)), 60);
}

#define STORED_LEVEL_KEY @"key for storing last used level"

//save as integer hash
+ (BBLevelType)savedLevel {
    BBLevelType level = unhashLevel([[NSUserDefaults standardUserDefaults] integerForKey:STORED_LEVEL_KEY]);
    if ((NSUInteger)level.person >= PEOPLE_NAMES.count ||
        (NSUInteger)level.location >= LOCATION_NAMES.count ||
        (NSUInteger)level.pathogenType >= PATHOGEN_NAMES.count) {
        return unhashLevel(0);
    }
    return level;
}

- (void)saveLevel {
    [[NSUserDefaults standardUserDefaults] setInteger:levelHash(self.currentLevel) forKey:STORED_LEVEL_KEY];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end

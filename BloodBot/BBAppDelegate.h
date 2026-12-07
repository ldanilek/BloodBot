//
//  BBAppDelegate.h
//  BloodBot
//
//  Created by Lee Danilek on 3/5/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

//in this game, you direct a small robot through the bloodstream to a target region. Hit red blood cells for oxygen power and avoid white blood cells. Run into pathogens to collect them / kill them. 

#import <UIKit/UIKit.h>

@interface BBAppDelegate : UIResponder <UIApplicationDelegate>

@end

@interface BBSceneDelegate : UIResponder <UIWindowSceneDelegate>

@property (strong, nonatomic) UIWindow *window;

@end
